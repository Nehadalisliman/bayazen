const functions = require("firebase-functions");
const admin = require("firebase-admin");
admin.initializeApp();

// Automation: Send notification to students when a teacher creates a new course
exports.onCourseCreated = functions.firestore
    .document("courses/{courseId}")
    .onCreate(async (snapshot, context) => {
        const courseData = snapshot.data();
        const courseTitle = courseData.title || courseData.name || "دورة تعليمية جديدة";

        const payload = {
            notification: {
                title: "كورس جديد متوفر الآن! 📚",
                body: `تم إضافة كورس جديد بعنوان: ${courseTitle}`,
                clickAction: "FLUTTER_NOTIFICATION_CLICK",
            },
            data: {
                courseId: context.params.courseId,
                type: "new_course",
            },
        };

        return admin.messaging().sendToTopic("all_students", payload);
    });
