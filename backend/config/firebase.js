const admin = require('firebase-admin');

// Note: Ensure that FIREBASE_SERVICE_ACCOUNT is set in your environment
// or you pass a path to your service account key file.
const initializeFirebase = () => {
  try {
    // Using application default credentials or explicitly passing creds
    if (!admin.apps.length) {
      admin.initializeApp({
        // credential: admin.credential.applicationDefault() 
        // For development, mock or skip if credentials aren't ready
      });
      console.log('Firebase Admin Initialized');
    }
  } catch (error) {
    console.error('Firebase Admin Initialization Error:', error);
  }
};

module.exports = { admin, initializeFirebase };
