import { auth, createUserWithEmailAndPassword, db, setDoc, doc } from "./firebase.js";

const form = document.getElementById("signupForm");

form.addEventListener("submit", async (e) => {
  e.preventDefault();

  const name = document.getElementById("name").value;
  const email = document.getElementById("email").value;
  const password = document.getElementById("password").value;

  try {
    console.log("Attempting to create account...");
    const userCred = await createUserWithEmailAndPassword(auth, email, password);
    const user = userCred.user;
    console.log("Auth account created:", user.email);

    // Save user info to Firestore
    console.log("Saving user data to Firestore...");
    await setDoc(doc(db, "admins", user.uid), {
      name: name,
      email: email,
      role: "admin",
      uid: user.uid,
      createdAt: new Date()
    });

    console.log("Firestore data saved.");
    alert("Account Created ✅");

    // تحويل للوجن
    window.location.href = "P login.html";
  } catch (error) {
    console.error("Signup error:", error);
    alert(error.message);
  }
});

// Password Toggle Logic
const togglePassword = document.getElementById("togglePassword");
const passwordInput = document.getElementById("password");

togglePassword.addEventListener("click", () => {
  const type = passwordInput.getAttribute("type") === "password" ? "text" : "password";
  passwordInput.setAttribute("type", type);
  
  // Toggle icon
  togglePassword.classList.toggle("fa-eye");
  togglePassword.classList.toggle("fa-eye-slash");
});
