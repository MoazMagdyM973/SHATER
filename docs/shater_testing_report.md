# تقارير اختبار تطبيق شاطر (Shater Test Cases Report)

يوضح هذا المستند جداول حالات الاختبار (Test Cases) المطبقة على تطبيق **شاطر (Shater)** للتأكد من خلوه من الأخطاء ومطابقته لمتطلبات التشغيل. تم استخراج السيناريوهات والبيانات بناءً على الكود المصدري الفعلي للتطبيق.

---

## 1. مواصفات بيئة الاختبار (Test Environment & Metadata)

| البند (Field) | التفاصيل (Details) |
| :--- | :--- |
| **رقم حالة الاستخدام (Use Case ID)** | UC 01 |
| **اسم التطبيق (App Name)** | تطبيق شاطر التعليمي (Shater App) |
| **منشئ التقرير (Created By)** | معاذ مجدي (Moaz Magdy) |
| **المراجع (Reviewed By)** | د. أحمد حافظ (Dr. Ahmed Hafez) |
| **نظام التشغيل (OS / Platform)** | Android (إصدار 12 فما فوق) |
| **نوع الجهاز المستخدم (Device Tested)** | Emulator / Redmi Device |
| **حالة الاختبار النهائية (Status)** | ناجح (Pass) |
| **تاريخ الاختبار (Date Tested)** | 01/06/2026 |

---

## 2. جدول 1: نتائج اختبار شاشة إنشاء الحساب (Registration User App)

| Test Scenario | Test Cases | Test Steps | Test Data | Expected Result | Actual Result | Pass/Fail | Final Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| **Verify First Name Field** | First name cannot be empty | Leave first_name empty and submit | N/A | An error message "first_name is required" should be shown | As Expected | Pass | Pass |
| **Verify Last Name Field** | Last name cannot be empty | Leave last_name empty and submit | N/A | An error message "last_name is required" should be shown | As Expected | Pass | Pass |
| **Verify Email Field** | Email must be in correct format | Enter an invalid email format and submit | `user@email` | An error message "Enter valid email" should be shown | As Expected | Pass | Pass |
| **Verify Password Field** | Password cannot be empty | Leave password empty and submit | N/A | An error message "password is required" should be shown | As Expected | Pass | Pass |
| | Password must be at least 6 characters | Enter a 5-character password | `12345` | An error message "Min 6 characters" should be shown | As Expected | Pass | Pass |
| **Verify Password Confirmation** | Confirm password must match password | Enter non-matching password and confirm password | Password: `123456`<br>Confirm: `123457` | An error message "Not matching!" should be shown | As Expected | Pass | Pass |
| **Submit Registration** | All data is valid and email is unique | Fill all fields with valid data and submit | First: `Moaz`<br>Last: `Magdy`<br>Email: `moaz@test.com`<br>Pass: `123456` | Account created successfully in Firebase and navigated to "Choose Profile" screen | As Expected | Pass | Pass |
| | Email is already registered | Try to sign up with an email that already exists | Email: `moaz@test.com` | A snackbar message "This email is already registered" should be shown | As Expected | Pass | Pass |

---

## 3. جدول 2: نتائج اختبار شاشة تسجيل الدخول (Login User App)

| Test Scenario | Test Cases | Test Steps | Test Data | Expected Result | Actual Result | Pass/Fail | Final Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| **Verify Email Field** | Email cannot be empty | Leave email field empty and submit | N/A | Validation fails / field is required | As Expected | Pass | Pass |
| **Verify Password Field** | Password cannot be empty | Leave password field empty and submit | N/A | Validation fails / field is required | As Expected | Pass | Pass |
| **Verify Credentials** | Invalid credentials | Enter incorrect email or password | Email: `moaz@test.com`<br>Password: `wrongpass` | A SnackBar error message "Invalid login details" is shown | As Expected | Pass | Pass |
| **Successful Login** | Valid credentials | Enter correct registered email and password | Email: `moaz@test.com`<br>Password: `123456` | Logs in successfully and navigates to "Choose Profile" screen | As Expected | Pass | Pass |
| **Forgot Password** | Navigate to reset screen | Tap on "Forgot Password" link | N/A | Redirected to Forget Password screen to request reset link | As Expected | Pass | Pass |

---

## 4. جدول 3: نتائج اختبار تعديل الملف الشخصي (Update/Edit User Profile)

| Test Scenario | Test Cases | Test Steps | Test Data | Expected Result | Actual Result | Pass/Fail | Final Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| **Update First & Last Name** | Valid name string | Change first or last name and tap Save | First Name: `Ahmed`<br>Last Name: `Ali` | Profile updates successfully in Firebase Firestore | As Expected | Pass | Pass |
| **Update Phone Number** | Valid phone format | Enter new phone number and tap Save | Phone: `01234567890` | Phone number is saved successfully | As Expected | Pass | Pass |
| **Upload Profile Image** | Upload new image | Select a profile picture from gallery and tap Save | `image.jpg` | Image is uploaded to Firebase Storage and new URL is saved to user profile | As Expected | Pass | Pass |

---

## 5. جدول 4: نتائج اختبار إضافة طفل جديد (Add Child Profile)

| Test Scenario | Test Cases | Test Steps | Test Data | Expected Result | Actual Result | Pass/Fail | Final Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| **Verify Name Field** | Child name cannot be empty | Leave name empty and tap Continue | N/A | An error message "Required" is shown under the name field | As Expected | Pass | Pass |
| **Verify Birthdate** | Birthdate must be selected | Do not select a birthdate and tap Continue | N/A | A SnackBar message "please_select_birthdate" is shown | As Expected | Pass | Pass |
| **Select Avatar** | Choose character icon | Tap on one of the avatars (e.g. lion, horse) | Selected: `Lion` | Avatar is highlighted with a blue border and selected as profile picture | As Expected | Pass | Pass |
| **Create Child Profile** | All data is valid | Enter valid name, select date of birth and avatar, tap Continue | Name: `Omar Moaz`<br>DOB: `10-05-2018`<br>Avatar: `lion` | Child profile is saved in Firestore `kids` subcollection and navigates back | As Expected | Pass | Pass |

---

## 6. جدول 5: نتائج اختبار نموذج تقديم الطالب للمدارس (School Application Form)

| Test Scenario | Test Cases | Test Steps | Test Data | Expected Result | Actual Result | Pass/Fail | Final Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| **Verify Required Fields** | Fields cannot be empty | Try to submit with missing info | N/A | validation messages "This field is required" are shown | As Expected | Pass | Pass |
| **Verify File Upload** | File is required | Submit form without uploading birth certificate PDF | N/A | A SnackBar showing "Please complete all fields and upload the file" | As Expected | Pass | Pass |
| **Upload Document** | PDF upload check | Click upload and select a PDF file | `birth_cert.pdf` | Document is uploaded to Firebase Storage and success snackbar "File Uploaded Successfully" is shown | As Expected | Pass | Pass |
| **Prevent Duplicate Application** | Prevent same child submitting twice | Try to submit an application for a child who already applied | Child National ID: `318051201025` | A SnackBar showing "This child is already applied to this school" | As Expected | Pass | Pass |
| **Generate ID & Submit** | Generate user-friendly Student ID | Submit application for a new child | Child Name: `Omar`<br>ID: `318051201025`<br>Grade: `Primary 1` | System generates a unique Student ID (e.g. `S001`) via Firebase Transaction and shows success dialog | As Expected | Pass | Pass |

---

## 7. جدول 6: نتائج اختبار حل الكويز ومراجعة الدرجات (English Quiz & Review)

| Test Scenario | Test Cases | Test Steps | Test Data | Expected Result | Actual Result | Pass/Fail | Final Result |
| :--- | :--- | :--- | :--- | :--- | :--- | :---: | :---: |
| **Verify Speech Synthesis** | TTS audio plays | Open the quiz screen and click volume icon | N/A | FlutterTts speaks the question out loud in English | As Expected | Pass | Pass |
| **Select Answer** | Handle correct/incorrect options | Tap on the correct or incorrect option | Selected option | Selection is saved, and quiz transitions to the next question after 500ms | As Expected | Pass | Pass |
| **Save Score to Firebase** | Save final result | Finish all 10 questions of the quiz | Score: `8 / 10` | The score is stored in the Firestore `quiz_results` collection linked to the active child | As Expected | Pass | Pass |
| **Quiz Review Screen** | Display correct answers | View results on the Quiz Review Screen | N/A | Show final score, correct/incorrect badges, and confetti celebration if score >= 5 | As Expected | Pass | Pass |
