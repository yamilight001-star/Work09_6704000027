# การบ้าน API & JSON + State Management — Mini Shop

**ผู้พัฒนา:** นายจิรวัฒน์ สงวนกุลเศรษฐ์  รหัสนักศึกษา 6704000027

ต่อยอดจาก shopping_cart_app ของอาจารย์ ทำครบ 4 ข้อ

| ข้อ | ทำอะไร | ไฟล์ |
|---|---|---|
| 1 | ปุ่มลบ (ถังขยะ) + `Dismissible` ปัดซ้ายเพื่อลบในหน้าตะกร้า | `screens/cart_screen.dart` |
| 2 | `FavoriteProvider` + ไอคอนหัวใจบนการ์ด + หน้ารายการโปรด + `MultiProvider` | `providers/favorite_provider.dart`, `screens/favorites_screen.dart`, `main.dart` |
| 3 | ชำระเงิน = `POST https://dummyjson.com/carts/add` Body `{userId, products:[{id, quantity}]}` แสดง Loading ระหว่างส่ง, Error ถ้าล้มเหลว และ `clear()` เมื่อสำเร็จเท่านั้น | `services/api_service.dart` (`checkout`), `screens/cart_screen.dart` |
| 4 | (ท้าทาย) ค้นหาด้วย `GET /products/search?q=...` | `services/api_service.dart` (`searchProducts`), `screens/product_list_screen.dart` |

## วิธีรัน
```
flutter create --platforms=android .
flutter pub get
flutter run
```
(คำสั่งแรกสร้างโฟลเดอร์ android/ ให้ ถ้ามีไฟล์ test/widget_test.dart ถูกสร้างขึ้นมาให้ลบทิ้ง)
