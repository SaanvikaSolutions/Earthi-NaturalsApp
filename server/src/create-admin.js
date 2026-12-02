import 'dotenv/config';
import mongoose from 'mongoose';
import bcrypt from 'bcryptjs';
import { connectDB } from './config/db.js';
import { User } from './models/User.js';

async function createOrCheckAdmin() {
  try {
    await connectDB();

    // Check if an admin already exists
    const existingAdmin = await User.findOne({ role: 'admin' });
    if (existingAdmin) {
      console.log('👑 Existing Admin User found in MongoDB:');
      console.log(`- Name: ${existingAdmin.name}`);
      console.log(`- Email: ${existingAdmin.email}`);
      console.log(`- Phone: ${existingAdmin.phoneNumber}`);
      console.log(`- Role: ${existingAdmin.role}`);
      console.log('\n(Note: Passwords are encrypted with bcrypt for security).');
      return;
    }

    // If none exists, create a default admin account
    const adminEmail = 'admin@earthinaturals.com';
    const adminPassword = 'AdminPassword123!';
    const passwordHash = await bcrypt.hash(adminPassword, 10);

    const newAdmin = await User.findOneAndUpdate(
      { email: adminEmail },
      {
        name: 'Earthi Admin',
        email: adminEmail,
        phoneNumber: 9999999999,
        password: passwordHash,
        role: 'admin',
      },
      { upsert: true, new: true }
    );

    console.log('✅ New Admin Account successfully created in MongoDB:');
    console.log(`- Email:    ${adminEmail}`);
    console.log(`- Password: ${adminPassword}`);
    console.log(`- Phone:    9999999999`);
    console.log(`- Role:     ${newAdmin.role}`);
    console.log('\nYou can now use these credentials to log in or manage the app.');
  } catch (err) {
    console.error('❌ Error checking/creating admin:', err.message);
  } finally {
    await mongoose.disconnect();
    process.exit(0);
  }
}

createOrCheckAdmin();
