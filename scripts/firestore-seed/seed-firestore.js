import admin from "firebase-admin";
import { readFileSync } from "node:fs";
import { resolve } from "node:path";

/**
 * Usage:
 * 1) Create Firebase service account JSON.
 * 2) Place it at scripts/firestore-seed/serviceAccountKey.json
 * 3) Run:
 *    cd scripts/firestore-seed
 *    npm install
 *    npm run seed
 */

const serviceAccountPath = resolve(process.cwd(), "serviceAccountKey.json");
const serviceAccount = JSON.parse(readFileSync(serviceAccountPath, "utf8"));

admin.initializeApp({
  credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();

const users = [
  { id: "teacher_001", name: "Ms. Ayesha", email: "teacher1@school.com", role: "teacher" },
  { id: "student_001", name: "Ali Khan", email: "student1@school.com", role: "student" },
  { id: "student_002", name: "Sara Iqbal", email: "student2@school.com", role: "student" },
  { id: "parent_001", name: "Mr. Khan", email: "parent1@school.com", role: "parent" }
];

const homework = [
  {
    id: "hw_001",
    teacherId: "teacher_001",
    title: "Math Algebra Worksheet",
    description: "Solve all equations from chapter 4.",
    dueDate: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 3 * 24 * 60 * 60 * 1000))
  },
  {
    id: "hw_002",
    teacherId: "teacher_001",
    title: "Science Reflection",
    description: "Write a short note on photosynthesis.",
    dueDate: admin.firestore.Timestamp.fromDate(new Date(Date.now() + 5 * 24 * 60 * 60 * 1000))
  }
];

const submissions = [
  {
    id: "sub_001",
    studentId: "student_001",
    homeworkId: "hw_001",
    content: "Answers submitted by Ali.",
    grade: 72
  },
  {
    id: "sub_002",
    studentId: "student_002",
    homeworkId: "hw_001",
    content: "Answers submitted by Sara.",
    grade: 48
  }
];

async function seedCollection(collectionName, docs) {
  const batch = db.batch();
  for (const doc of docs) {
    const ref = db.collection(collectionName).doc(doc.id);
    batch.set(ref, doc, { merge: true });
  }
  await batch.commit();
  console.log(`Seeded ${docs.length} documents in '${collectionName}'`);
}

async function run() {
  try {
    await seedCollection("users", users);
    await seedCollection("homework", homework);
    await seedCollection("submissions", submissions);
    console.log("Firestore seed completed successfully.");
  } catch (error) {
    console.error("Seed failed:", error);
    process.exitCode = 1;
  } finally {
    await admin.app().delete();
  }
}

run();
