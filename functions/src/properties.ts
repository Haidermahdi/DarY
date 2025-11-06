import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

/**
 * When a property is created, update owner's property count
 */
export const onPropertyCreated = functions.firestore
  .document('properties/{propertyId}')
  .onCreate(async (snap, context) => {
    const property = snap.data();
    const ownerId = property.ownerId;

    if (!ownerId) return;

    try {
      const userRef = db.collection('users').doc(ownerId);
      await userRef.update({
        propertyCount: admin.firestore.FieldValue.increment(1),
      });

      console.log(`✅ Property count updated for user: ${ownerId}`);
    } catch (error) {
      console.error('❌ Error updating property count:', error);
    }
  });

/**
 * When a property is deleted, update owner's property count
 */
export const onPropertyDeleted = functions.firestore
  .document('properties/{propertyId}')
  .onDelete(async (snap, context) => {
    const property = snap.data();
    const ownerId = property.ownerId;

    if (!ownerId) return;

    try {
      const userRef = db.collection('users').doc(ownerId);
      await userRef.update({
        propertyCount: admin.firestore.FieldValue.increment(-1),
      });

      console.log(`✅ Property count decremented for user: ${ownerId}`);
    } catch (error) {
      console.error('❌ Error updating property count:', error);
    }
  });
