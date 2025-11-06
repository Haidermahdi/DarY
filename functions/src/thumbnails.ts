import * as functions from 'firebase-functions';
import * as admin from 'firebase-admin';
import * as sharp from 'sharp';
import * as path from 'path';
import * as os from 'os';
import * as fs from 'fs';

const storage = admin.storage();

/**
 * Generate thumbnails when images are uploaded
 */
export const generateThumbnail = functions.storage
  .object()
  .onFinalize(async (object) => {
    const filePath = object.name;
    if (!filePath) return;

    // Only process property images
    if (!filePath.startsWith('properties/')) return;

    // Don't process thumbnails
    if (filePath.includes('_thumb_')) return;

    const bucket = storage.bucket(object.bucket);
    const fileName = path.basename(filePath);
    const fileDir = path.dirname(filePath);
    const tempFilePath = path.join(os.tmpdir(), fileName);
    const tempThumbPath = path.join(os.tmpdir(), `thumb_${fileName}`);

    try {
      // Download file
      await bucket.file(filePath).download({ destination: tempFilePath });

      // Generate 600px thumbnail
      await sharp(tempFilePath)
        .resize(600, 600, {
          fit: 'inside',
          withoutEnlargement: true,
        })
        .jpeg({ quality: 80 })
        .toFile(tempThumbPath);

      // Upload thumbnail
      const thumbPath = path.join(fileDir, `thumb_600_${fileName}`);
      await bucket.upload(tempThumbPath, {
        destination: thumbPath,
        metadata: {
          contentType: 'image/jpeg',
          metadata: {
            originalFile: filePath,
          },
        },
      });

      console.log(`✅ Thumbnail created: ${thumbPath}`);

      // Cleanup
      fs.unlinkSync(tempFilePath);
      fs.unlinkSync(tempThumbPath);
    } catch (error) {
      console.error('❌ Thumbnail generation failed:', error);
    }
  });

/**
 * Optimize property images on upload
 */
export const optimizePropertyImage = functions.storage
  .object()
  .onFinalize(async (object) => {
    const filePath = object.name;
    if (!filePath) return;

    // Only process original property images
    if (!filePath.startsWith('properties/')) return;
    if (filePath.includes('_thumb_') || filePath.includes('_optimized_')) return;

    const bucket = storage.bucket(object.bucket);
    const fileName = path.basename(filePath);
    const fileDir = path.dirname(filePath);
    const tempFilePath = path.join(os.tmpdir(), fileName);
    const tempOptimizedPath = path.join(os.tmpdir(), `optimized_${fileName}`);

    try {
      // Download file
      await bucket.file(filePath).download({ destination: tempFilePath });

      // Optimize (1200px max width, 85% quality)
      await sharp(tempFilePath)
        .resize(1200, 1200, {
          fit: 'inside',
          withoutEnlargement: true,
        })
        .jpeg({ quality: 85 })
        .toFile(tempOptimizedPath);

      // Upload optimized version
      const optimizedPath = path.join(fileDir, `optimized_${fileName}`);
      await bucket.upload(tempOptimizedPath, {
        destination: optimizedPath,
        metadata: {
          contentType: 'image/jpeg',
          metadata: {
            originalFile: filePath,
          },
        },
      });

      console.log(`✅ Image optimized: ${optimizedPath}`);

      // Cleanup
      fs.unlinkSync(tempFilePath);
      fs.unlinkSync(tempOptimizedPath);
    } catch (error) {
      console.error('❌ Image optimization failed:', error);
    }
  });
