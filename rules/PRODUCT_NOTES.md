# OKKO Stay Product Notes

## Huong di API va du lieu

App nay huong toi cong dong va mien phi cho user, nen khong nen phu thuoc qua nang vao API tra phi ngay tu dau.

Huong hop ly cho MVP:

- Dung Apple MapKit/CoreLocation de tim cho nghi gan user neu app chi chay iOS.
- Neu can du lieu manh hon, co the dung Google Places API nhung phai gioi han quota, cache ket qua va chi goi khi can.
- Review, anh, binh luan va diem danh gia nen do cong dong dong gop va luu trong backend rieng.
- Moi dia diem nen luu cac thong tin co ban: ten, dia chi, toa do, sourcePlaceID neu co, danh sach review cua user.

## Cach tiet kiem chi phi

- Khong goi API lien tuc moi lan user keo man hinh.
- Cache ket qua theo khu vuc, vi du o ban do 1-3 km.
- Neu dia diem da co trong database cua minh thi uu tien dung du lieu cua minh.
- Chi refresh du lieu dinh ky hoac khi user bam cap nhat.
- Khong lay anh tu Google neu chua can, vi anh cung co the tinh phi.
- Dat quota cung trong Google Cloud neu dung Google Places API de tranh bi tru tien bat ngo.

## Dinh vi san pham

Nen xem app nhu mot san pham review cong dong hon la app booking.

Tap trung vao cac thong tin ma user that su can:

- Cho nghi co sach khong.
- Co an toan khong.
- Anh co dung thuc te khong.
- Chu nha/nhan vien co on khong.
- Co phu thu bat ngo khong.
- Khu vuc xung quanh co tien va yen tam khong.

Nhung thu chua can lam ngay:

- Ton phong realtime.
- Gia chinh xac theo tung ngay.
- Tich hop dat phong truc tiep.
- Tich hop Booking/Expedia/Amadeus o giai doan dau.

## Monetization ma van giu app free

- Donation hoac goi supporter.
- Affiliate booking sau nay, nhung can minh bach voi user.
- Quang cao rat it neu bat buoc phai co.
- Doi tac dia phuong, nhung review va quang cao phai tach bach.

Ket luan tam thoi: bat dau bang MapKit cho tim gan user, database review rieng va cho cong dong them/sua dia diem. Khi co user that va nhu cau ro hon thi moi can nhac Google Places, Booking, Amadeus hoac Expedia.
