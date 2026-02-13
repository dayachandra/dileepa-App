const { onDocumentCreated } = require("firebase-functions/v2/firestore");
const { initializeApp } = require("firebase-admin/app");
const { getMessaging } = require("firebase-admin/messaging");
const { getFirestore } = require("firebase-admin/firestore");
const logger = require("firebase-functions/logger");

initializeApp();

exports.sendNewOrderNotification = onDocumentCreated("bookings/{bookingId}", async (event) => {
  const doc = event.data.data();
  logger.info("New booking added:", doc);

  // Example message
  const message = {
    notification: {
      title: "New Booking Received",
      body: `Customer: ${doc.groom} & ${doc.bride} | Date: ${doc.weddingDate}`,
    },
    topic: "orders",
  };

  try {
    await getMessaging().send(message);
    logger.info("Notification sent successfully!");
  } catch (error) {
    logger.error("Error sending notification:", error);
  }
});
