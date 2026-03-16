# Smart Vision Journal

แอปจดบันทึกอัจฉริยะด้วย AI สำหรับ Lab Exam 2

## 📋 รายละเอียดโปรเจค

**Smart Vision Journal** เป็นแอปพลิเคชันจดบันทึกสมัยใหม่ที่รวมเทคโนโลยี AI และ Machine Learning เข้ามาช่วยในการจัดการบันทึกประจำวัน พัฒนาด้วย Flutter และใช้ Clean Architecture

### 🎯 วัตถุประสงค์
- จดบันทึกประจำวันอย่างมีระบบ
- แยกวิเคราะห์ข้อความจากรูปภาพด้วย AI
- สรุปเนื้อหาบันทึกอัตโนมัติ
- จัดการแท็กและค้นหาบันทึก
- ทำงานได้ทั้งแบบออนไลน์และออฟไลน์

## 🏗️ สถาปัตยกรรม

### Clean Architecture
```
lib/
├── core/                 # ฟังก์ชันหลัก (Constants, Errors, Utils)
├── domain/              # ตรรกะธุรกิจ (Entities, Repositories, Use Cases)
├── data/                # การจัดการข้อมูล (Data Sources, Repository Implementations)
├── presentation/        # ส่วนแสดงผล (Pages, BLoC, Routes)
└── services/            # บริการภายนอก (Database, Cache, AI)
```

### 📦 โครงสร้างโฟลเดอร์
```
lib/
├── core/
│   ├── constants/
│   ├── error/
│   └── utils/
├── domain/
│   ├── entities/
│   ├── repositories/
│   └── usecases/
├── data/
│   ├── datasources/
│   ├── models/
│   └── repositories/

### ตัวแปร Environment
สร้างไฟล์ `.env` ใน root directory:
```env
GEMINI_API_KEY=your_gemini_api_key_here
```

## Architecture

### โครงสร้าง Clean Architecture
```
lib/
├── core/                 # Core utilities และ constants
├── domain/              # Business logic และ entities
│   ├── entities/        # Domain entities
│   ├── repositories/    # Repository interfaces
│   └── usecases/        # Business use cases
├── data/                # Data layer
│   ├── datasources/     # Local และ remote data sources
│   ├── models/          # Data models
│   └── repositories/    # Repository implementations
├── presentation/        # UI layer
│   ├── bloc/           # State management
│   ├── pages/          # App screens
│   └── widgets/        # Reusable UI components
└── services/            # External services
```

### เทคโนโลยีหลัก
- **State Management**: BLoC pattern
- **Database**: SQLite (sqflite)
- **Dependency Injection**: get_it
- **Navigation**: auto_route
- **AI Integration**: Google ML Kit + Gemini API
- **Local Storage**: SharedPreferences, Hive

### การไหลของข้อมูล
```
UI → BLoC → Repository → Data Source → Database
```

### ฟีเจอร์หลัก
- 📸 ถ่ายรูปและจดจำข้อความ
- 🤖 วิเคราะห์ด้วย AI สรุปเนื้อหา
- 🏷️ สร้างแท็กอัตโนมัติ
- 💾 เก็บข้อมูลออฟไลน์
- 🔍 ค้นหาข้อความเต็ม
- 📱 UI ที่ตอบสนองได้พร้อม animation

## 🤝 การมีส่วนร่วม

1. Fork repository: https://github.com/tawannatadee/lab-Exam-2.git
2. สร้าง feature branch
3. ทำการเปลี่ยนแปล
4. เพิ่ม tests สำหรับ functionality ใหม่
5. รัน tests ทั้งหมดและมั่นใจว่าผ่าน
6. ส่ง pull request

## 📞 ติดต่อ

หากมีคำถามหรือข้อสงสัย สามารถติดต่อได้ที่:
- **GitHub**: https://github.com/tawannatadee/lab-Exam-2.git
- **Email**: 6611130078@mut.ac.th

## 📝 License

โปรเจกต์นี้พัฒนาสำหรับการศึกษา (Lab Exam 2)
