import json
import os
from fastapi import FastAPI, BackgroundTasks, Query
from fastapi.responses import JSONResponse
from fastapi.middleware.cors import CORSMiddleware
from scraper import run_scraper, scrape_nearby_stays, OUTPUT_FILE

app = FastAPI(
    title="OKKO Stay Scraper & Sync API",
    description="API tự động cào và đồng bộ dữ liệu homestay/khách sạn từ Google Maps cho OKKO Stay App",
    version="1.0.0"
)

# Enable CORS for Flutter Web / iPad access
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=False,
    allow_methods=["*"],
    allow_headers=["*"],
)

@app.get("/")
def read_root():
    return {
        "status": "online",
        "service": "OKKO Stay Scraper Backend",
        "endpoints": {
            "get_stays": "/api/stays",
            "trigger_crawl": "/api/crawl",
            "crawl_nearby": "/api/crawl_nearby"
        }
    }

@app.get("/api/stays")
def get_stays():
    """Trả về toàn bộ danh sách lưu trú đã cào từ Google Maps."""
    if not os.path.exists(OUTPUT_FILE):
        run_scraper()

    try:
        with open(OUTPUT_FILE, "r", encoding="utf-8") as f:
            data = json.load(f)
        return data
    except Exception as e:
        return JSONResponse(
            status_code=500,
            content={"error": f"Lỗi đọc cơ sở dữ liệu: {str(e)}"}
        )

@app.get("/api/crawl")
def trigger_crawl(
    background_tasks: BackgroundTasks,
    query: str = Query(default="homestay Đà Lạt", description="Từ khóa tìm kiếm trên Google Maps"),
    limit: int = Query(default=20, ge=1, le=100, description="Số lượng chỗ ở tối đa cần cào")
):
    """Kích hoạt tác vụ cào dữ liệu Google Maps mới."""
    def task():
        run_scraper(query=query, limit=limit)

    background_tasks.add_task(task)
    return {
        "status": "processing",
        "message": f"Đã kích hoạt cào dữ liệu Google Maps cho từ khóa '{query}' với giới hạn {limit} địa điểm.",
        "note": "Kết quả sẽ tự động lưu vào database và cập nhật cho App Flutter."
    }

@app.get("/api/crawl_nearby")
def crawl_nearby(
    lat: float = Query(..., ge=-90.0, le=90.0, description="Vĩ độ (Latitude) của vị trí người dùng"),
    lon: float = Query(..., ge=-180.0, le=180.0, description="Kinh độ (Longitude) của vị trí người dùng"),
    radius_km: float = Query(default=5.0, ge=0.5, le=50.0, description="Bán kính cào địa điểm tính theo KM (Mặc định 5.0km)")
):
    """Cào và lọc các địa điểm lưu trú trên Google Maps / OSM trong bán kính radius_km (mặc định 5km) xung quanh GPS người dùng."""
    try:
        stays = scrape_nearby_stays(user_lat=lat, user_lon=lon, radius_km=radius_km)
        return stays
    except Exception as e:
        return JSONResponse(
            status_code=500,
            content={"error": f"Lỗi cào địa điểm xung quanh vị trí: {str(e)}"}
        )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000)
