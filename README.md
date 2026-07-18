<div align="center">
<img width="1200" height="475" alt="GHBanner" src="https://ai.google.dev/static/site-assets/images/share-ais-513315318.png" />
</div>

# Run and deploy your AI Studio app

This contains everything you need to run your app locally.

View your app in AI Studio: https://ai.studio/apps/943016ba-c32d-4557-a234-ba60198e07ef

## Run Locally

**Prerequisites:**  Node.js


1. Install dependencies:
   `npm install`
2. Set the `GEMINI_API_KEY` in [.env.local](.env.local) to your Gemini API key
3. Run the app:
   `npm run dev`
   # 🗳️ Online Voting System

An Online Voting System built using **React (Vite + TypeScript)** for the frontend and **Spring Boot** for the backend. The application provides a secure and user-friendly platform for conducting online elections, allowing voters to cast votes digitally while enabling administrators to manage elections efficiently.

---

## 📌 Features

- 🔐 User Authentication (Login/Register)
- 🗳️ Create and Manage Elections
- 👥 Candidate Management
- ✅ Secure Voting Process
- 📊 Election Dashboard
- 📈 View Election Results
- 🌐 REST API Integration
- 📱 Responsive User Interface

---

## 🛠️ Tech Stack

### Frontend
- React
- TypeScript
- Vite
- CSS

### Backend
- Spring Boot
- Java
- Maven

### Database
- MySQL

---

## 📂 Project Structure

```
Online-Voting-System/
│
├── src/                     # React Frontend
├── assets/
├── voting-backend/          # Spring Boot Backend
│   ├── controller/
│   ├── model/
│   ├── repository/
│   ├── config/
│   └── resources/
│
├── package.json
├── vite.config.ts
└── README.md
```

---

## 🚀 Installation

### Clone the Repository

```bash
git clone https://github.com/your-username/Online-Voting-system.git
```

### Frontend Setup

```bash
npm install
npm run dev
```

The frontend will start at:

```
http://localhost:5173
```

---

### Backend Setup

Navigate to the backend folder:

```bash
cd voting-backend
```

Run the Spring Boot application:

```bash
mvn spring-boot:run
```

The backend will start at:

```
http://localhost:8080
```

---

## ⚙️ Configure Database

Update the database configuration inside:

```
voting-backend/src/main/resources/application.properties
```

Example:

```properties
spring.datasource.url=jdbc:mysql://localhost:3306/votingdb
spring.datasource.username=root
spring.datasource.password=your_password

spring.jpa.hibernate.ddl-auto=update
```

---

## 📸 Screens

- Login Page
- Dashboard
- Election List
- Candidate Details
- Voting Page
- Results Dashboard

---

## 📦 API Modules

- Authentication
- Elections
- Candidates
- Voting
- Results

---

## 👩‍💻 Author

**Niranjani Gudduru**

GitHub:
https://github.com/gudduruniranjani

---

## 📄 License

This project is developed for educational and learning purposes.

---

## ⭐ Future Enhancements

- Email Verification
- OTP Authentication
- Live Result Charts
- Admin Analytics Dashboard
- Blockchain-based Voting
- Biometric Authentication
- Mobile Application Support

---

## 🤝 Contributing

Contributions are welcome!

1. Fork the repository
2. Create a new branch

```bash
git checkout -b feature-name
```

3. Commit your changes

```bash
git commit -m "Added new feature"
```

4. Push to your branch

```bash
git push origin feature-name
```

5. Create a Pull Request

---

⭐ If you found this project helpful, don't forget to give it a star on GitHub!
