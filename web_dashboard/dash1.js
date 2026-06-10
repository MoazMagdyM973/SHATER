// 1. الاستيراد الصحيح (تأكد من اسم الملف firebase-config.js)
import { auth, db } from "./firebase.js";
import {
  onAuthStateChanged,
  signOut,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-auth.js";
import {
  collection,
  onSnapshot,
  query,
  where,
  orderBy,
  doc,
  getDoc
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-firestore.js";

// متغيرات لحفظ الـ Charts عشان نحدثها بدون تهنيج
let enrolledChart, statusChart;

// 2. حماية الصفحة وتحديد بيانات المدرسة اللي عاملة Login
onAuthStateChanged(auth, async (user) => {
  if (!user) {
    window.location.href = "P login.html";
  } else {
    try {
      console.log("Checking user role for UID:", user.uid);
      
      // 1. شوف هل المستخدم ده (موظف) في جدول الـ admins؟
      const userDoc = await getDoc(doc(db, "admins", user.uid));
      let effectiveSchoolId = user.uid; // الافتراضي

      if (userDoc.exists()) {
        const userData = userDoc.data();
        if (userData.schoolId) {
          // ده موظف، وديه لمدرسته
          effectiveSchoolId = userData.schoolId;
          console.log("Confirmed: User is Staff. Routing to School:", effectiveSchoolId);
        } else {
          console.log("Confirmed: User is Primary Admin.");
        }
      } else {
        // لو مش موجود في admins، يبقى هو مدير مدرسة مسجل جديد (الأدمن الأصلي)
        console.log("User not in admins table, assuming Primary Admin.");
      }

      // 3. هات بيانات المؤسسة
      const schoolDoc = await getDoc(doc(db, "schools", effectiveSchoolId));
      let schoolName = "";
      if (schoolDoc.exists() && schoolDoc.data().schoolName) {
        schoolName = schoolDoc.data().schoolName;
        document.getElementById("dashboardSchoolName").innerText = schoolName;
      } else {
        document.getElementById("dashboardSchoolName").innerText = "School Profile Required";
      }

      // 4. سحب البيانات بالـ ID الموحد
      startRealtimeUpdates(effectiveSchoolId, schoolName);
      fetchLatestAnnouncement();
      
    } catch (e) {
      console.error("Dashboard Auth Error:", e);
    }
  }
});

// New function for Super Admin Broadcasts
function fetchLatestAnnouncement() {
    const qAnn = query(collection(db, "announcements"), orderBy("timestamp", "desc"));
    onSnapshot(qAnn, (snapshot) => {
        if (!snapshot.empty) {
            const data = snapshot.docs[0].data();
            const banner = document.getElementById("announcementBanner");
            if (banner) {
                document.getElementById("annSubject").innerText = data.subject;
                document.getElementById("annMessage").innerText = data.message;
                banner.classList.remove("hidden");
            }
        }
    });
}

// 3. دالة جلب البيانات اللحظية (Real-time)
function startRealtimeUpdates(schoolId, schoolName, isUniversity) {
  // كود سحب الطلبات (Applications) الموجهة للمدرسة دي باستخدام schoolName لعدم وجود schoolId بالطلبات
  // وتجنب استخدام orderBy لعدم طلب composite index مع الـ where
  const qApps = schoolName
    ? query(collection(db, "applications"), where(isUniversity ? "universityName" : "schoolName", "==", schoolName))
    : query(collection(db, "applications"), where(isUniversity ? "universityId" : "schoolId", "==", schoolId));

  onSnapshot(qApps, (snapshot) => {
    // تحديث الرقم في الـ UI
    const appCount = snapshot.size;
    const appElement = document.getElementById("totalApps");
    if (appElement) appElement.innerText = appCount.toLocaleString();

    // حساب الحالات للدائرة (Approved, Pending, Rejected)
    let stats = { APPROVED: 0, PENDING: 0, REJECTED: 0 };
    snapshot.forEach((doc) => {
      const status = doc.data().status?.toUpperCase() || "PENDING";
      if (stats[status] !== undefined) stats[status]++;
    });

    // تحديث الرسم البياني
    updateDonutChart(Object.values(stats));
    updateBarChart(appCount);
  }, (error) => {
    console.error("Firestore Error Apps:", error);
  });

  // كود سحب عدد الطلاب المقبولين في المدرسة دي
  const qStudents = query(
    collection(db, "students"),
    where("status", "==", "APPROVED")
  ); // We will filter by schoolId in memory if the index is missing, or query it directly if index exists.

  onSnapshot(qStudents, (snapshot) => {
    // Filter by schoolId in memory to avoid needing a composite index immediately
    const students = snapshot.docs.map(d => d.data()).filter(s => s.schoolId === schoolId || !s.schoolId); // Temp fallback if schoolId wasn't saved before
    const studentsElement = document.getElementById("totalStudents");
    if (studentsElement) studentsElement.innerText = students.length.toLocaleString();
  }, (error) => {
    console.error("Firestore Error Students:", error);
  });
}

// 4. دالة تحديث الـ Bar Chart (إحصائيات التسجيل)
function updateBarChart(currentCount) {
  const canvas = document.getElementById("enrolledChart");
  if (!canvas) return;
  const ctx = canvas.getContext("2d");

  if (enrolledChart) enrolledChart.destroy();

  enrolledChart = new Chart(ctx, {
    type: "bar",
    data: {
      labels: ["Feb", "Mar", "Apr", "May"],
      datasets: [
        {
          label: "Total Applications",
          data: [10, 25, 40, currentCount], // الرقم الحقيقي بيظهر في May
          backgroundColor: "#4880FF",
          borderRadius: 5,
        },
      ],
    },
    options: {
      responsive: true,
      maintainAspectRatio: false,
      plugins: { legend: { display: false } },
    },
  });
}

// 5. دالة تحديث الـ Donut Chart (حالات الطلبات)
function updateDonutChart(dataValues) {
  const canvas = document.getElementById("statusChart");
  if (!canvas) return;
  const ctx = canvas.getContext("2d");

  if (statusChart) statusChart.destroy();

  statusChart = new Chart(ctx, {
    type: "doughnut",
    data: {
      labels: ["Approved", "Pending", "Rejected"],
      datasets: [
        {
          data: dataValues,
          backgroundColor: ["#00B69B", "#FFCC32", "#F44336"],
          borderWidth: 0,
        },
      ],
    },
    options: {
      responsive: true,
      cutout: "75%",
      plugins: { legend: { display: false } },
    },
  });
}

// 6. تسجيل الخروج (Logout)
const handleLogout = async (e) => {
  e.preventDefault();
  if (confirm("Are you sure you want to logout?")) {
    await signOut(auth);
    window.location.href = "P login.html";
  }
};

document.getElementById("logoutBtn")?.addEventListener("click", handleLogout);
document.getElementById("logoutBtnSidebar")?.addEventListener("click", handleLogout);

