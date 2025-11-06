import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';

const db = admin.firestore();

/**
 * When a message is created, update conversation last message
 */
export const onMessageCreated = functions.firestore
  .document('conversations/{conversationId}/messages/{messageId}')
  .onCreate(async (snap, context) => {
    const message = snap.data();
    const conversationId = context.params.conversationId;

    try {
      const conversationRef = db.collection('conversations').doc(conversationId);
      
      await conversationRef.update({
        lastMessage: message.text || '',
        lastMessageTime: message.timestamp || admin.firestore.FieldValue.serverTimestamp(),
        unreadCount: admin.firestore.FieldValue.increment(1),
      });

      console.log(`✅ Conversation updated: ${conversationId}`);
      
      // TODO: Send push notification to recipient
    } catch (error) {
      console.error('❌ Error updating conversation:', error);
    }
  });
