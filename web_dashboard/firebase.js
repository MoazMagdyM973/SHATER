import { initializeApp } from "https://www.gstatic.com/firebasejs/10.12.2/firebase-app.js";

import {
  getAuth,
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  sendPasswordResetEmail,
  onAuthStateChanged,
  signOut,
  GoogleAuthProvider,
  signInWithPopup,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-auth.js";

import {
  getFirestore,
  collection,
  getDocs,
  addDoc,
  doc,
  setDoc,
  getDoc,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-firestore.js";

import {
  getStorage,
  ref,
  uploadBytes,
  getDownloadURL,
} from "https://www.gstatic.com/firebasejs/10.12.2/firebase-storage.js";

// ================= FIREBASE CONFIG =================
const firebaseConfig = {
  apiKey: "AIzaSyA9mUpdOErDtX37B36vR6EQJesAcltZJ2M",
  authDomain: "shater-app-9719c.firebaseapp.com",
  projectId: "shater-app-9719c",
  storageBucket: "shater-app-9719c.firebasestorage.app", // ✔ FIXED
  messagingSenderId: "276986466106",
  appId: "1:276986466106:web:09d8b12b6035f30b45ca03",
  measurementId: "G-X1TJ2YQKQ7",
};

// ================= INIT =================
const app = initializeApp(firebaseConfig);

// ================= SERVICES =================
export const auth = getAuth(app);
export const db = getFirestore(app);
export const storage = getStorage(app);

// ================= EXPORTS =================
export {
  signInWithEmailAndPassword,
  createUserWithEmailAndPassword,
  sendPasswordResetEmail,
  onAuthStateChanged,
  signOut,
  GoogleAuthProvider,
  signInWithPopup,
  collection,
  getDocs,
  addDoc,
  doc,
  setDoc,
  getDoc,
  ref,
  uploadBytes,
  getDownloadURL,
};
