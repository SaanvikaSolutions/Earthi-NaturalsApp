import 'dotenv/config';
import mongoose from 'mongoose';
import { connectDB } from './config/db.js';
import { Category } from './models/Category.js';
import { Product } from './models/Product.js';

const initialCategories = [
  {
    name: 'Skin care',
    subcategories: [
      { name: 'Serums' },
      { name: 'Cleansers' },
      { name: 'Creams' },
    ],
  },
  {
    name: 'Hair care',
    subcategories: [
      { name: 'Hair Oils' },
      { name: 'Hair Serums' },
      { name: 'Shampoos' },
    ],
  },
  {
    name: 'Body Care',
    subcategories: [
      { name: 'Lotions' },
      { name: 'Body Wash' },
    ],
  },
  {
    name: 'Baby Care',
    subcategories: [
      { name: 'Baby Massage Oil' },
      { name: 'Baby Wash' },
    ],
  },
];

const initialProducts = [
  {
    pid: 'p1',
    productName: 'Anti-aging Serum',
    categoryName: 'Skin care',
    subcategoryName: 'Serums',
    description:
      "A premium anti-aging serum formulated with effective herbs and oils. It firms, smooths and revitalises skin, free from harmful chemicals. Experience nature's power for radiant, youthful skin.",
    ingredients: 'Kumkumadi Tailam, Saffron, Sandalwood Oil, Almond Oil, Vitamin E',
    howToUse: 'Apply 3-4 drops on clean, damp face and neck. Gently massage in upward circular motions.',
    imgurls: ['https://images.unsplash.com/photo-1620916566398-39f1143ab7be?auto=format&fit=crop&w=600&q=80'],
    pricings: [
      {
        uid: 'p1_30ml',
        unit: 'ml',
        quantity: 30,
        price: 1099,
        discount: 15,
        finalPrice: 949,
        inStock: true,
        stockCount: 50,
      },
    ],
    reviews: [{ rating: 5 }, { rating: 4 }, { rating: 5 }],
  },
  {
    pid: 'p2',
    productName: 'Revitalizing Cleanser',
    categoryName: 'Skin care',
    subcategoryName: 'Cleansers',
    description:
      "A gentle yet effective cleanser that removes impurities while preserving your skin's natural moisture barrier.",
    ingredients: 'Neem Extract, Tulsi, Aloe Vera, Green Tea, Tea Tree Oil',
    howToUse: 'Wet face with lukewarm water. Massage gently for 1 minute and rinse thoroughly.',
    imgurls: ['https://images.unsplash.com/photo-1556228720-195a672e8a03?auto=format&fit=crop&w=600&q=80'],
    pricings: [
      {
        uid: 'p2_100ml',
        unit: 'ml',
        quantity: 100,
        price: 699,
        discount: 28,
        finalPrice: 499,
        inStock: true,
        stockCount: 40,
      },
    ],
    reviews: [{ rating: 5 }, { rating: 4 }],
  },
  {
    pid: 'p3',
    productName: 'Brightening Hair Serum',
    categoryName: 'Hair care',
    subcategoryName: 'Hair Serums',
    description:
      'This premium hair serum is formulated with effective herbs and oils. It fortifies roots, minimises loss, and encourages healthy growth, free from harmful chemicals.',
    ingredients: 'Bhringraj, Brahmi, Hibiscus, Rosemary Essential Oil, Argan Oil',
    howToUse: 'Apply a few drops on damp scalp and hair lengths. Style as usual.',
    imgurls: ['https://images.unsplash.com/photo-1608248597359-5975e5330a10?auto=format&fit=crop&w=600&q=80'],
    pricings: [
      {
        uid: 'p3_50ml',
        unit: 'ml',
        quantity: 50,
        price: 999,
        discount: 34,
        finalPrice: 659,
        inStock: true,
        stockCount: 30,
      },
    ],
    reviews: [{ rating: 5 }, { rating: 5 }, { rating: 4 }],
  },
  {
    pid: 'p4',
    productName: 'Ayurvedic Hair Growth Oil',
    categoryName: 'Hair care',
    subcategoryName: 'Hair Oils',
    description:
      'A time-honoured Ayurvedic blend that nourishes the scalp, strengthens roots and promotes thicker, healthier hair growth.',
    ingredients: 'Amla, Shikakai, Methi, Sesame Oil, Coconut Oil, Castor Oil',
    howToUse: 'Warm the oil slightly and massage gently onto scalp. Leave overnight or for at least 1 hour before wash.',
    imgurls: ['https://images.unsplash.com/photo-1608248597402-4632b851f5bb?auto=format&fit=crop&w=600&q=80'],
    pricings: [
      {
        uid: 'p4_200ml',
        unit: 'ml',
        quantity: 200,
        price: 3599,
        discount: 52,
        finalPrice: 1699,
        inStock: true,
        stockCount: 60,
      },
    ],
    reviews: [{ rating: 5 }, { rating: 5 }, { rating: 5 }],
  },
  {
    pid: 'p5',
    productName: 'Unisex Day Cream',
    categoryName: 'Skin care',
    subcategoryName: 'Creams',
    description:
      'A lightweight daily moisturiser that hydrates and protects, suitable for all skin types.',
    ingredients: 'Saffron Extract, Sandalwood, Shea Butter, SPF 25 minerals',
    howToUse: 'Smooth evenly onto cleansed face and neck every morning.',
    imgurls: ['https://images.unsplash.com/photo-1598440947619-2c35fc9aa908?auto=format&fit=crop&w=600&q=80'],
    pricings: [
      {
        uid: 'p5_50g',
        unit: 'g',
        quantity: 50,
        price: 899,
        discount: 16,
        finalPrice: 749,
        inStock: true,
        stockCount: 35,
      },
    ],
    reviews: [{ rating: 4 }, { rating: 5 }],
  },
  {
    pid: 'p6',
    productName: 'Nourishing Scalp Oil',
    categoryName: 'Hair care',
    subcategoryName: 'Hair Oils',
    description:
      'Deeply nourishing scalp oil that soothes, conditions and revitalises for a healthier scalp environment.',
    ingredients: 'Tea Tree, Jojoba Oil, Neem, Almond Oil, Peppermint',
    howToUse: 'Part hair into sections and apply directly to the scalp. Massage for 5-10 minutes.',
    imgurls: ['https://images.unsplash.com/photo-1608248597359-5975e5330a10?auto=format&fit=crop&w=600&q=80'],
    pricings: [
      {
        uid: 'p6_100ml',
        unit: 'ml',
        quantity: 100,
        price: 2599,
        discount: 62,
        finalPrice: 986,
        inStock: true,
        stockCount: 25,
      },
    ],
    reviews: [{ rating: 5 }, { rating: 4 }],
  },
];

async function seed() {
  try {
    await connectDB();
    console.log('🌱 Seeding database...');

    // 1. Seed Categories
    const categoryMap = new Map();
    for (const catData of initialCategories) {
      let cat = await Category.findOne({ name: catData.name });
      if (!cat) {
        cat = await Category.create({
          name: catData.name,
          enabled: true,
          subcategories: catData.subcategories,
        });
        console.log(`+ Category added: ${cat.name}`);
      } else {
        console.log(`= Category exists: ${cat.name}`);
      }
      categoryMap.set(cat.name, cat);
    }

    // 2. Seed Products
    for (const prodData of initialProducts) {
      const cat = categoryMap.get(prodData.categoryName);
      let subcategoryId = null;
      if (cat && prodData.subcategoryName) {
        const sub = (cat.subcategories || []).find((s) => s.name === prodData.subcategoryName);
        if (sub) subcategoryId = sub._id;
      }

      const productDoc = {
        pid: prodData.pid,
        productName: prodData.productName,
        category: cat ? cat._id : null,
        subcategory: subcategoryId,
        description: prodData.description,
        ingredients: prodData.ingredients,
        howToUse: prodData.howToUse,
        imgurls: prodData.imgurls,
        pricings: prodData.pricings,
        available: true,
        reviews: prodData.reviews,
        updatedDate: new Date(),
      };

      await Product.findOneAndUpdate(
        { pid: prodData.pid },
        { $set: productDoc },
        { upsert: true, new: true }
      );
      console.log(`+ Product seeded: ${prodData.productName} (${prodData.pid})`);
    }

    console.log('✅ Seeding complete!');
  } catch (err) {
    console.error('❌ Seeding failed:', err.message);
  } finally {
    await mongoose.disconnect();
    process.exit(0);
  }
}

seed();
