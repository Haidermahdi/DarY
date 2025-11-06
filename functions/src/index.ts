import * as admin from 'firebase-admin';

admin.initializeApp();

// Export all functions
export { generateThumbnail, optimizePropertyImage } from './thumbnails';
export { onPropertyCreated, onPropertyDeleted } from './properties';
export { onMessageCreated } from './messages';
export { onUserCreated } from './users';
