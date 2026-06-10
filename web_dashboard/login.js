import { auth, signInWithEmailAndPassword, GoogleAuthProvider, signInWithPopup } from "./firebase.js";

const form = document.getElementById("loginForm");

// Toast Helper
function showToast(msg, type = "info") {
    const toast = document.getElementById("toast");
    if (!toast) return;
    toast.textContent = msg;
    toast.className = `show ${type}`;
    setTimeout(() => { toast.className = ""; }, 3500);
}

form.addEventListener("submit", async (e) => {
  e.preventDefault();
  const btn = form.querySelector(".btn-login");
  const originalText = btn.innerHTML;

  const email = document.getElementById("email").value;
  const password = document.getElementById("password").value;

  btn.disabled = true;
  btn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Loading...';

  try {
    const userCredential = await signInWithEmailAndPassword(auth, email, password);
    const user = userCredential.user;

    console.log("Login Success for:", user.email, "UID:", user.uid);
    showToast("تم تسجيل الدخول بنجاح ✅", "success");

    // التحقق من السوبر أدمن
    if (user.email === "admin@shater.com") {
        setTimeout(() => { window.location.href = "super-admin.html"; }, 1000);
    } else {
        setTimeout(() => { window.location.href = "dashbourd.html"; }, 1000);
    }
  } catch (error) {
    let msg = "فشل تسجيل الدخول. تأكد من البيانات.";
    if (error.code.includes("invalid") || error.code.includes("wrong")) msg = "الإيميل أو كلمة المرور غير صحيحة";
    showToast(msg, "error");
  } finally {
    btn.disabled = false;
    btn.innerHTML = originalText;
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

// Google Login Logic
const googleBtn = document.querySelector(".btn-google");
if (googleBtn) {
  googleBtn.addEventListener("click", async () => {
    const provider = new GoogleAuthProvider();
    const originalText = googleBtn.innerHTML;
    googleBtn.disabled = true;
    googleBtn.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> Connecting...';

    try {
      const result = await signInWithPopup(auth, provider);
      const user = result.user;
      
      showToast("تم الدخول بجوجل بنجاح ✅", "success");
      
      if (user.email === "admin@shater.com") {
        setTimeout(() => { window.location.href = "super-admin.html"; }, 1000);
      } else {
        setTimeout(() => { window.location.href = "dashbourd.html"; }, 1000);
      }
    } catch (error) {
      console.error("Google Login Error:", error);
      showToast("حدث خطأ أثناء الدخول بجوجل", "error");
    } finally {
      googleBtn.disabled = false;
      googleBtn.innerHTML = originalText;
    }
  });
}
