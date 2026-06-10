import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";
import { auth, db, collection, getDocs, addDoc, doc, setDoc, getDoc, signInWithEmailAndPassword } from "./firebase.js";
import { 
    updatePassword, 
    EmailAuthProvider, 
    reauthenticateWithCredential, 
    createUserWithEmailAndPassword, 
    signOut,
    onAuthStateChanged,
    getAuth
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-auth.js";
import { 
    onSnapshot, 
    query, 
    orderBy,
    where
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-firestore.js";

// ================= SECONDARY APP FOR ADDING ADMINS =================
// This prevents the current admin from being logged out when creating a new user
const secondaryConfig = {
    apiKey: "AIzaSyA9mUpdOErDtX37B36vR6EQJesAcltZJ2M",
    authDomain: "shater-app-9719c.firebaseapp.com",
    projectId: "shater-app-9719c",
    storageBucket: "shater-app-9719c.firebasestorage.app",
    messagingSenderId: "276986466106",
    appId: "1:276986466106:web:09d8b12b6035f30b45ca03",
};
const secondaryApp = initializeApp(secondaryConfig, "Secondary");
const secondaryAuth = initializeApp(secondaryConfig, "SecondaryAuth"); // Just a label

// ================= UI HELPERS =================
function showToast(message, type = "success") {
    const toast = document.getElementById("toast");
    toast.innerText = message;
    toast.style.backgroundColor = type === "error" ? "#e03131" : "#333";
    toast.className = "show";
    setTimeout(() => { toast.className = ""; }, 3000);
}

// ================= AUTH STATE & PROFILE =================
onAuthStateChanged(auth, async (user) => {
    if (user) {
        // 1. تحديد هوية المستخدم (أدمن ولا موظف)
        const adminDoc = await getDoc(doc(db, "admins", user.uid));
        let effectiveSchoolId = user.uid;
        let userData = { name: "Admin", role: "Administrator" };

        if (adminDoc.exists()) {
            userData = adminDoc.data();
            if (userData.schoolId) {
                effectiveSchoolId = userData.schoolId; // ده موظف، نستخدم ID المدرسة بتاعته
            }
        }

        document.getElementById("userName").innerText = userData.name || "Admin";
        document.getElementById("userRole").innerText = userData.role || "Administrator";
        
        loadStaff(effectiveSchoolId); // تحميل الموظفين بناءً على ID المدرسة
    } else {
        window.location.href = "P login.html";
    }
});

// ================= PASSWORD STRENGTH LOGIC =================
const newPassInput = document.getElementById('newPass');
const strengthBar = document.getElementById('strengthBar');
const strengthText = document.getElementById('strengthText');

newPassInput.addEventListener('input', function() {
    const val = this.value;
    let strength = 0;
    if (val.length > 5) strength += 20;
    if (val.length > 8) strength += 20;
    if (/[A-Z]/.test(val)) strength += 20;
    if (/[0-9]/.test(val)) strength += 20;
    if (/[^A-Za-z0-9]/.test(val)) strength += 20;

    strengthBar.style.width = strength + '%';
    if (strength <= 40) {
        strengthBar.style.backgroundColor = '#fa5252';
        strengthText.innerText = 'Weak';
        strengthText.style.color = '#fa5252';
    } else if (strength <= 80) {
        strengthBar.style.backgroundColor = '#fab005';
        strengthText.innerText = 'Medium';
        strengthText.style.color = '#fab005';
    } else {
        strengthBar.style.backgroundColor = '#40c057';
        strengthText.innerText = 'Strong';
        strengthText.style.color = '#40c057';
    }
});

// ================= CHANGE PASSWORD =================
document.getElementById("passwordForm").addEventListener("submit", async (e) => {
    e.preventDefault();
    const btn = e.target.querySelector("button");
    const originalText = btn.innerHTML;
    
    const currentPass = document.getElementById("currentPass").value;
    const newPass = document.getElementById("newPass").value;
    const confirmPass = document.getElementById("confirmPass").value;

    if (newPass !== confirmPass) return showToast("Passwords do not match!", "error");
    if (newPass.length < 6) return showToast("Password too short!", "error");

    btn.innerHTML = '<i class="fa-solid fa-spinner loader"></i> Updating...';
    btn.disabled = true;

    try {
        const user = auth.currentUser;
        const credential = EmailAuthProvider.credential(user.email, currentPass);
        
        // Re-authenticate first
        await reauthenticateWithCredential(user, credential);
        // Update password
        await updatePassword(user, newPass);
        
        showToast("Password updated successfully!");
        e.target.reset();
        strengthBar.style.width = "0%";
    } catch (error) {
        console.error(error);
        showToast(error.message, "error");
    } finally {
        btn.innerHTML = originalText;
        btn.disabled = false;
    }
});

// ================= FETCH & LIST ADMINS (FILTERED) =================
const adminsList = document.getElementById("adminsList");
const loadStaff = (schoolId) => {
    console.log("Loading staff for school:", schoolId);
    const q = query(
        collection(db, "admins"), 
        where("schoolId", "==", schoolId)
    );

    onSnapshot(q, (snapshot) => {
        adminsList.innerHTML = "";
        if (snapshot.empty) {
            console.log("No staff found for this admin.");
            adminsList.innerHTML = '<tr><td colspan="3" class="py-8 text-center text-slate-400 text-sm">No staff members found for your school yet.</td></tr>';
            return;
        }
        snapshot.forEach((doc) => {
            const data = doc.data();
            const initials = data.name ? data.name.split(" ").map(n => n[0]).join("").toUpperCase() : "ST";
            
            const row = `
                <tr>
                    <td class="py-4">
                        <div class="flex items-center gap-3">
                            <div class="w-8 h-8 rounded-lg bg-blue-50 flex items-center justify-center text-blue-600 text-[10px] font-bold">${initials}</div>
                            <div>
                                <p class="text-sm font-bold text-slate-700">${data.name}</p>
                                <p class="text-[10px] text-slate-400">${data.email}</p>
                            </div>
                        </div>
                    </td>
                    <td class="py-4 text-xs font-semibold text-slate-500">${data.role}</td>
                    <td class="py-4 text-right"><span class="status-badge badge-success">Active</span></td>
                </tr>
            `;
            adminsList.insertAdjacentHTML("beforeend", row);
        });
    }, (error) => {
        console.error("Staff fetch error:", error);
        adminsList.innerHTML = '<tr><td colspan="3" class="py-8 text-center text-red-400 text-sm">Error loading staff list.</td></tr>';
    });
};

// ================= ADD NEW STAFF =================
document.getElementById("adminForm").addEventListener("submit", async (e) => {
    e.preventDefault();
    const btn = e.target.querySelector("button");
    const originalText = btn.innerHTML;

    const name = document.getElementById("adminName").value;
    const email = document.getElementById("adminEmail").value;
    const role = document.getElementById("adminRole").value;
    
    // تحديد ID المدرسة الصحيح (لو اللي بيكريه موظف أصلاً)
    const userDoc = await getDoc(doc(db, "admins", auth.currentUser.uid));
    let effectiveSchoolId = auth.currentUser.uid;
    if (userDoc.exists() && userDoc.data().schoolId) {
        effectiveSchoolId = userDoc.data().schoolId;
    }

    if (!name || !email) return showToast("Please fill all fields", "error");

    btn.innerHTML = '<i class="fa-solid fa-spinner loader"></i> Creating...';
    btn.disabled = true;

    try {
        const tempApp = initializeApp(secondaryConfig, `TempApp_${Date.now()}`);
        const authInstance = getAuth(tempApp);
        
        const userCred = await createUserWithEmailAndPassword(authInstance, email, "123456");
        
        await setDoc(doc(db, "admins", userCred.user.uid), {
            name,
            email,
            role,
            uid: userCred.user.uid,
            schoolId: effectiveSchoolId, // استخدام الـ ID الموحد للمدرسة
            createdBy: auth.currentUser.uid,
            createdAt: new Date()
        });

        showToast(`Staff member ${name} created successfully!`);
        e.target.reset();
        await signOut(authInstance);
    } catch (error) {
        console.error(error);
        showToast(error.message, "error");
    } finally {
        btn.innerHTML = originalText;
        btn.disabled = false;
    }
});

// ================= LOGOUT LOGIC =================
const logoutHandler = async () => {
    if (confirm("Are you sure you want to sign out?")) {
        try {
            await signOut(auth);
            window.location.href = "P login.html";
        } catch (error) {
            showToast("Error signing out", "error");
        }
    }
};

document.getElementById("logoutBtnSidebar")?.addEventListener("click", logoutHandler);
