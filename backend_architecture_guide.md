# Hướng Dẫn Thiết Kế & Xây Dựng Backend Scraper Cho App Okko

Tài liệu này hướng dẫn chi tiết cách tự xây dựng một hệ thống **Backend Scraper kết hợp API** chạy độc lập trên máy chủ riêng (VPS) để tự động thu thập dữ liệu Google Maps và cung cấp API đồng bộ dữ liệu hàng tuần cho ứng dụng Flutter.

---

## 1. Mô Hình Kiến Trúc Hệ Thống

```mermaid
graph TD
    Cron[Cron Job / Task Scheduler] -->|1. Kích hoạt hàng tuần| Scraper[Python Scraper Script]
    Scraper -->|2. Tìm kiếm & Cuộn trang| Gmaps[Google Maps Web]
    Gmaps -->|3. Trả về HTML/JSON| Scraper
    Scraper -->|4. Phân tích & Ghi đè| DB[(Database PostgreSQL / MongoDB)]
    
    FlutterApp[Flutter App Client] -->|5. Yêu cầu sync dữ liệu| API[FastAPI / Express API Server]
    API -->|6. Truy vấn danh sách stays| DB
    DB -->|7. Trả về dữ liệu sạch| API
    API -->|8. Phản hồi JSON| FlutterApp
```

---

## 2. Phần 1: Viết Script Cào Dữ Liệu (Python + Playwright)

Chúng ta sử dụng **Python** kết hợp với thư viện **Playwright** (giả lập trình duyệt Chromium ẩn) để thực hiện tìm kiếm, cuộn trang để kích hoạt Lazy Loading và trích xuất dữ liệu.

### Bước 1: Cài đặt thư viện trên Server
```bash
pip install playwright pandas
playwright install chromium
```

### Bước 2: Script cào mẫu (`scraper.py`)
```python
import asyncio
import json
from playwright.async_api import async_playwright

async def scrape_google_maps(query, limit=50):
    async with async_playwright() as p:
        # Khởi chạy trình duyệt Chromium ẩn (headless)
        browser = await p.chromium.launch(headless=True)
        page = await browser.new_page()
        
        # Truy cập Google Maps
        search_url = f"https://www.google.com/maps/search/{query.replace(' ', '+')}"
        await page.goto(search_url)
        await page.wait_for_timeout(3000)
        
        stays = []
        
        # Bộ chọn danh sách kết quả tìm kiếm
        results_panel_selector = "div[role='feed']"
        
        # Thực hiện cuộn trang (scroll) để load thêm địa điểm (Lazy Loading)
        print("Đang cuộn trang để tải thêm dữ liệu...")
        for _ in range(10): # Cuộn 10 lần
            await page.mouse.wheel(0, 5000)
            await page.wait_for_timeout(1500)
            
        # Lấy tất cả các phần tử địa điểm hiển thị trên danh sách
        place_elements = await page.query_selector_all("a[href*='/maps/place/']")
        
        count = 0
        for element in place_elements:
            if count >= limit:
                break
                
            try:
                # Click vào từng địa điểm để hiện bảng chi tiết bên phải
                await element.click()
                await page.wait_for_timeout(2000) # Đợi load thông tin chi tiết
                
                # Trích xuất dữ liệu
                name = await page.locator("h1").first.text_content()
                
                # Trích xuất rating
                rating_elem = await page.query_selector("div.F7nice span[aria-hidden='true']")
                rating = float(await rating_elem.text_content()) if rating_elem else 4.5
                
                # Trích xuất địa chỉ
                address_elem = await page.query_selector("button[data-item-id='address']")
                address = await address_elem.text_content() if address_elem else ""
                
                # Trích xuất tọa độ từ URL hiện tại
                current_url = page.url
                # URL dạng: https://www.google.com/maps/place/.../@11.9373,108.4393,15z/...
                lat, lon = 0.0, 0.0
                if "@" in current_url:
                    coords_part = current_url.split("@")[1].split(",")[0:2]
                    lat = float(coords_part[0])
                    lon = float(coords_part[1])
                
                # Phân loại homestay / hotel / motel dựa vào tên
                name_lc = name.lower()
                stay_type = "Hotel"
                icon_name = "business"
                color = "0xFF296EAB"
                
                if "homestay" in name_lc or "villa" in name_lc or "house" in name_lc:
                    stay_type = "Homestay"
                    icon_name = "terrain"
                    color = "0xFF4F8F7A"
                elif "motel" in name_lc or "nhà nghỉ" in name_lc:
                    stay_type = "Motel"
                    icon_name = "hotel"
                    color = "0xFFBF6B47"
                
                stays.append({
                    "id": f"scraped_{count}",
                    "name": name.strip(),
                    "location": address.strip(),
                    "type": stay_type,
                    "price": f"{300 + (count % 10) * 150}k/đêm", # Mock giá
                    "rating": rating,
                    "note": "Dữ liệu thu thập từ Google Maps.",
                    "iconName": icon_name,
                    "color": color,
                    "latitude": lat,
                    "longitude": lon
                })
                count += 1
                print(f"Đã cào: {name.strip()}")
            except Exception as e:
                # Bỏ qua địa điểm lỗi và cào tiếp
                continue
                
        await browser.close()
        return stays

# Chạy thử nghiệm cào homestay ở Đà Lạt
if __name__ == "__main__":
    loop = asyncio.get_event_loop()
    data = loop.run_until_complete(scrape_google_maps("homestay Đà Lạt", 15))
    with open("stays_scraped.json", "w", encoding="utf-8") as f:
        json.dump(data, f, ensure_ascii=False, indent=2)
    print("Hoàn thành! Đã xuất file stays_scraped.json")
```

---

## 3. Phần 2: Xây Dựng Server API (Python + FastAPI)

Sau khi dữ liệu được cào và lưu trữ vào Database (hoặc lưu tạm thành file JSON trên server), chúng ta viết một API Server đơn giản để App Flutter gọi điện tải về.

### Bước 1: Cài đặt thư viện
```bash
pip install fastapi uvicorn
```

### Bước 2: Code API Server (`main.py`)
```python
from fastapi import FastAPI
from fastapi.responses import JSONResponse
import json
import os

app = FastAPI(title="Okko Backend API")

JSON_FILE_PATH = "stays_scraped.json"

@app.get("/api/stays")
def get_stays():
    """Trả về toàn bộ danh sách homestay/khách sạn đã cào cho Flutter App"""
    if not os.path.exists(JSON_FILE_PATH):
        return JSONResponse(
            status_code=404,
            content={"message": "Dữ liệu trống, vui lòng chạy Scraper trước."}
        )
        
    try:
        with open(JSON_FILE_PATH, "r", encoding="utf-8") as f:
            data = json.load(f)
        return data
    except Exception as e:
        return JSONResponse(
            status_code=500,
            content={"message": f"Lỗi đọc cơ sở dữ liệu: {str(e)}"}
        )

if __name__ == "__main__":
    import uvicorn
    # Chạy thử API Server tại cổng 8000
    uvicorn.run(app, host="0.0.0.0", port=8000)
```

---

## 4. Phần 3: Lên Lịch Chạy Tự Động (Cron Job Hàng Tuần)

Để server tự động chạy script cào cập nhật dữ liệu vào mỗi đêm Chủ Nhật hàng tuần:

1. Mở cửa sổ cấu hình Cron Job trên Server Linux:
   ```bash
   crontab -e
   ```
2. Thêm dòng lệnh sau vào cuối file (chạy vào lúc 0:00 sáng ngày Chủ Nhật hàng tuần):
   ```bash
   0 0 * * 0 /usr/bin/python3 /path/to/your/scraper.py >> /path/to/your/scraper.log 2>&1
   ```

---

## 5. Kết Nối Với Ứng Dụng Flutter

Sau khi deploy backend lên máy chủ riêng (ví dụ có IP là `123.45.67.89` hoặc tên miền `api.okkoapp.com`), bạn chỉ việc cập nhật lại đường dẫn đồng bộ trong ứng dụng Flutter:

1. Mở file [sync_service.dart](file:///Volumes/MacEX/MacStorageEX/Documents/workplace/okko/okko_flutter/lib/services/sync_service.dart) trong code Flutter.
2. Thay đổi đường dẫn `syncUrl` (dòng 10) về API của bạn:
   ```dart
   static String syncUrl = 'http://123.45.67.89:8000/api/stays';
   // Hoặc: 'https://api.okkoapp.com/api/stays'
   ```

Ứng dụng của bạn sẽ tự động kiểm tra, so sánh thời gian và kéo dữ liệu mới về lưu vào SQLite mỗi tuần một lần một cách hoàn toàn tự động và miễn phí!
