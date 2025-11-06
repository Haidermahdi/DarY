import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

/**
 * When a user is created in Auth, create their Firestore profile
 */
export const onUserCreated = functions.auth.user().onCreate(async (user) => {
  try {
    const userRef = db.collection('users').doc(user.uid);
    
    await userRef.set({
      uid: user.uid,
      email: user.email || '',
      displayName: user.displayName || '',
      photoURL: user.photoURL || null,
      phone: user.phoneNumber || '',
      userType: 'user', // default: user, can be: agent, agency, admin
      plan: 'free', // default plan
      propertyCount: 0,
      favorites: [],
      createdAt: admin.firestore.FieldValue.serverTimestamp(),
      lastLogin: admin.firestore.FieldValue.serverTimestamp(),
    });

    console.log(`✅ User profile created: ${user.uid}`);
  } catch (error) {
    console.error('❌ Error creating user profile:', error);
  }
});
