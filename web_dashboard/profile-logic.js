// Firebase
import { db, auth, storage } from "./firebase.js";
import {
  doc,
  getDoc,
  setDoc,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-firestore.js";
import {
  onAuthStateChanged,
  signOut,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-auth.js";
import {
  ref,
  uploadBytes,
  getDownloadURL,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-storage.js";

// ✅ NEW (حل المشكلة)
let currentUser = null;

// Elements
const tbody = document.getElementById("gradesTableBody");
const docsInput = document.getElementById("docsInput");
const docsList = document.getElementById("docsList");

// Helper
const safeUpdate = (id, prop, value) => {
  const el = document.getElementById(id);
  if (el) el[prop] = value;
};

// ---------------- Grades ----------------
function createGradeRow(data = { name: "", age: "", price: "" }) {
  const row = document.createElement("tr");
  row.className = "grade-row"; // ✅ مهم

  row.innerHTML = `
    <td><input value="${data.name}" class="grade-name"/></td>
    <td><input value="${data.age}" class="grade-age"/></td>
    <td><input value="${data.price}" class="grade-price"/></td>
    <td><button class="del-btn">X</button></td>
  `;

  row.querySelector(".del-btn").onclick = () => row.remove();
  tbody.appendChild(row);
}

document.getElementById("addRowBtn")?.addEventListener("click", () => {
  createGradeRow();
});

// ---------------- Load Data ----------------
onAuthStateChanged(auth, async (user) => {
  if (!user) {
    location.href = "P login.html";
    return;
  }

  currentUser = user;

  let schoolId = user.uid;
  try {
    // Check if staff
    const userDoc = await getDoc(doc(db, "admins", user.uid));
    if (userDoc.exists() && userDoc.data().schoolId) {
        schoolId = userDoc.data().schoolId;
        console.log("Profile mode: Staff. School ID:", schoolId);
    }
  } catch(e) { console.error(e); }

  // Store globally for save logic
  window.currentSchoolId = schoolId;

  const snap = await getDoc(doc(db, "schools", schoolId));

  if (snap.exists()) {
    const d = snap.data();

    safeUpdate("schoolName", "value", d.name || "");
    safeUpdate("topSchoolName", "innerText", d.name || "");
    safeUpdate("schoolType", "value", d.schoolType || "");
    safeUpdate("mapLink", "value", d.locationUrl || "");
    safeUpdate("aboutSchool", "value", d.about || "");

    if (d.coverUrl) safeUpdate("coverPreview", "src", d.coverUrl);
    if (d.logoUrl) safeUpdate("logoPreview", "src", d.logoUrl);

    tbody.innerHTML = "";
    (d.availableGrades || []).forEach((g) =>
      createGradeRow({
        name: g.name,
        age: g.ageRange,
        price: g.price,
      }),
    );

    docsList.innerHTML = "";
    (d.documents || []).forEach((f) => {
      const li = document.createElement("li");
      li.innerHTML = `<a href="${f.url}" target="_blank">${f.name}</a>`;
      docsList.appendChild(li);
    });
  }
});

// ---------------- Upload ----------------
async function uploadFile(file, path) {
  const storageRef = ref(storage, path);
  const snap = await uploadBytes(storageRef, file);
  return await getDownloadURL(snap.ref);
}

// ---------------- Save ----------------
document
  .getElementById("saveProfileBtn")
  ?.addEventListener("click", async () => {
    // ❌ كان auth.currentUser
    const user = auth.currentUser || currentUser; // ✅ FIX

    if (!user) {
      alert("User not ready yet, try again");
      return;
    }

    let basicSuccess = false;

    // ✅ 1. Save basic data
    try {
      console.log("--- Starting School Profile Save ---");
      const data = {};
      const name = document.getElementById("schoolName")?.value;
      if (name) data.name = name;

      const schoolType = document.getElementById("schoolType")?.value;
      if (schoolType) data.schoolType = schoolType;

      const locationUrl = document.getElementById("mapLink")?.value;
      if (locationUrl) data.locationUrl = locationUrl;

      const about = document.getElementById("aboutSchool")?.value;
      if (about) data.about = about;

      const grades = [];

      document.querySelectorAll(".grade-row").forEach((row) => {
        const name = row.querySelector(".grade-name")?.value;
        const age = row.querySelector(".grade-age")?.value;
        const price = row.querySelector(".grade-price")?.value;

        if (name && price) {
          grades.push({ name, ageRange: age, price });
        }
      });

      if (grades.length > 0) {
        data.availableGrades = grades;
      }

      console.log("Validation - Data to be saved to Firestore:", data);

      const schoolId = window.currentSchoolId || user.uid;
      await setDoc(doc(db, "schools", schoolId), data, { merge: true });
      console.log("✅ Basic data saved successfully.");
      basicSuccess = true;
    } catch (err) {
      console.error("❌ Error saving basic data:", err);
      alert("Error saving basic data.");
      return; 
    }

    if (basicSuccess) {
      const schoolId = window.currentSchoolId || user.uid;

      // ✅ 2. Upload Cover Image
      const coverFile = document.getElementById("coverInput")?.files[0];
      if (coverFile) {
        try {
          console.log("Uploading cover photo...");
          const url = await uploadFile(coverFile, `schools/${schoolId}/cover.jpg`);
          await setDoc(doc(db, "schools", schoolId), { coverUrl: url }, { merge: true });
        } catch (e) { console.error(e); }
      }

      // ✅ 3. Upload Logo Image
      const logoFile = document.getElementById("logoInput")?.files[0];
      if (logoFile) {
        try {
          console.log("Uploading logo photo...");
          const url = await uploadFile(logoFile, `schools/${schoolId}/logo.jpg`);
          await setDoc(doc(db, "schools", schoolId), { logoUrl: url }, { merge: true });
        } catch (e) { console.error(e); }
      }

      // ✅ 4. Upload Documents
      if (docsInput?.files?.length) {
        const docsArr = [];
        for (let file of docsInput.files) {
          try {
            const url = await uploadFile(file, `schools/${schoolId}/docs/${file.name}`);
            docsArr.push({ name: file.name, url });
          } catch (e) { console.error(e); }
        }
        if (docsArr.length) {
          await setDoc(doc(db, "schools", schoolId), { documents: docsArr }, { merge: true });
        }
      }

      alert("Saved Successfully ✅ Check console for details.");
    }
  });

// ---------------- Logout ----------------
const handleProfileLogout = () => {
  if (confirm("Are you sure you want to logout?")) {
    signOut(auth).then(() => (location.href = "P login.html"));
  }
};
document.getElementById("logoutBtn")?.addEventListener("click", handleProfileLogout);
document.getElementById("logoutBtnSidebar")?.addEventListener("click", handleProfileLogout);

// ---------------- Preview ----------------
const preview = (inputId, imgId) => {
  const input = document.getElementById(inputId);
  input?.addEventListener("change", (e) => {
    if (e.target.files[0]) {
      safeUpdate(imgId, "src", URL.createObjectURL(e.target.files[0]));
    }
  });
};

preview("coverInput", "coverPreview");
preview("logoInput", "logoPreview");

// docs preview
docsInput?.addEventListener("change", () => {
  docsList.innerHTML = "";
  Array.from(docsInput.files).forEach((f) => {
    const li = document.createElement("li");
    li.textContent = f.name;
    docsList.appendChild(li);
  });
});
