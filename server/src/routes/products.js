import { Router } from 'express';
import crypto from 'node:crypto';
import mongoose from 'mongoose';
import { Product, shapeProduct } from '../models/Product.js';
import { Category } from '../models/Category.js';
import { requireAuth, requireAdmin } from '../middleware/auth.js';

const router = Router();

const isObjectId = (v) => mongoose.isValidObjectId(v) && String(v).length === 24;

/**
 * Resolves a category param (an ObjectId string OR a category name like
 * "Skin") to its ObjectId. Returns null if it can't be resolved.
 */
async function resolveCategoryId(value) {
  if (!value) return null;
  if (isObjectId(value)) return new mongoose.Types.ObjectId(value);
  const cat = await Category.findOne({ name: new RegExp(`^${escapeRegex(value)}$`, 'i') });
  return cat ? cat._id : null;
}

/**
 * Resolves a subcategory param (an ObjectId string OR a subcategory name) to
 * its ObjectId, optionally scoped to a known category id.
 */
async function resolveSubcategoryId(value, categoryId) {
  if (!value) return null;
  if (isObjectId(value)) return new mongoose.Types.ObjectId(value);
  const query = categoryId ? { _id: categoryId } : {};
  const cats = await Category.find(query);
  for (const cat of cats) {
    const sub = (cat.subcategories || []).find(
      (s) => (s.name || '').toLowerCase() === String(value).toLowerCase()
    );
    if (sub) return sub._id;
  }
  return null;
}

/**
 * GET /api/products?category=<id|name>&subcategory=<id|name>&q=&all=true
 * Lists available products, optionally filtered by category & subcategory.
 * Only admins can include unavailable products in the listing.
 */
router.get('/', (req, res, next) => {
  if (req.query.all !== 'true') return next();
  return requireAuth(req, res, () => requireAdmin(req, res, next));
}, async (req, res, next) => {
  try {
    const { category, subcategory, q, all } = req.query;
    const filter = {};

    // Only show published/available products unless ?all=true is passed.
    if (all !== 'true') filter.available = { $ne: false };

    if (category) {
      const categoryId = await resolveCategoryId(category);
      // Unresolvable category -> no products rather than everything.
      if (!categoryId) return res.json([]);
      filter.category = categoryId;

      if (subcategory) {
        const subId = await resolveSubcategoryId(subcategory, categoryId);
        if (!subId) return res.json([]);
        filter.subcategory = subId;
      }
    } else if (subcategory) {
      const subId = await resolveSubcategoryId(subcategory, null);
      if (!subId) return res.json([]);
      filter.subcategory = subId;
    }

    if (q) filter.productName = { $regex: escapeRegex(q), $options: 'i' };

    const products = await Product.find(filter).sort({ updatedDate: -1 });
    res.json(products.map(shapeProduct));
  } catch (err) {
    next(err);
  }
});

/** GET /api/products/:id — single product by `pid` (or Mongo _id). */
router.get('/:id', async (req, res, next) => {
  try {
    const { id } = req.params;
    const product = await Product.findOne(
      isObjectId(id) ? { $or: [{ pid: id }, { _id: id }] } : { pid: id }
    );
    if (!product) return res.status(404).json({ error: 'Product not found' });
    res.json(shapeProduct(product));
  } catch (err) {
    next(err);
  }
});

/** Builds a pricing row in the exact shape the `products` collection expects. */
function buildPricingRow(raw, pid) {
  const quantity = Number(raw?.quantity) || 50;
  const unit = String(raw?.unit ?? 'ml').trim() || 'ml';
  const mrp = Math.round(Number(raw?.mrp ?? raw?.price) || 0);
  const finalPrice = Math.round(Number(raw?.finalPrice ?? raw?.price) || mrp);
  const discount = mrp > 0 ? Math.max(0, Math.round(((mrp - finalPrice) / mrp) * 100)) : 0;
  const stockCount = Math.max(0, Math.round(Number(raw?.stockCount) || 50));
  return {
    uid: `${pid}_${quantity}${unit}`.toLowerCase().replace(/\s+/g, ''),
    unit,
    quantity,
    price: mrp,
    discount,
    finalPrice,
    inStock: stockCount > 0 && raw?.inStock !== false,
    stockCount,
  };
}

/** POST /api/products — admin only: create a new product. */
router.post('/', requireAuth, requireAdmin, async (req, res, next) => {
  try {
    const {
      name,
      category,
      subcategory,
      description = '',
      ingredients = '',
      howToUse = '',
      imageUrl = '',
      price,
      mrp,
      quantity = 50,
      unit = 'ml',
      stockCount = 50,
      available = true,
    } = req.body || {};

    if (!String(name ?? '').trim()) {
      return res.status(400).json({ error: 'Product name is required' });
    }
    const numPrice = Number(price);
    if (!Number.isFinite(numPrice) || numPrice <= 0) {
      return res.status(400).json({ error: 'Valid selling price is required' });
    }

    const categoryId = category ? await resolveCategoryId(category) : null;
    if (category && !categoryId) {
      return res.status(400).json({ error: 'Invalid category' });
    }
    const subcategoryId = subcategory
      ? await resolveSubcategoryId(subcategory, categoryId)
      : null;

    const pid = `p_${crypto.randomBytes(4).toString('hex')}`;
    const imgurls = String(imageUrl).trim() ? [String(imageUrl).trim()] : [];
    const pricing = buildPricingRow(
      { quantity, unit, mrp: mrp ?? numPrice, finalPrice: numPrice, stockCount },
      pid
    );

    const created = await Product.create({
      pid,
      productName: String(name).trim(),
      category: categoryId,
      subcategory: subcategoryId,
      description: String(description).trim(),
      ingredients: String(ingredients).trim(),
      howToUse: String(howToUse).trim(),
      imgurls,
      pricings: [pricing],
      available: available !== false,
      reviews: [],
      updatedDate: new Date(),
    });

    res.status(201).json(shapeProduct(created));
  } catch (err) {
    next(err);
  }
});

/** PATCH /api/products/:id — admin only: update an existing product. */
router.patch('/:id', requireAuth, requireAdmin, async (req, res, next) => {
  try {
    const { id } = req.params;
    const product = await Product.findOne(
      isObjectId(id) ? { $or: [{ pid: id }, { _id: id }] } : { pid: id }
    );
    if (!product) return res.status(404).json({ error: 'Product not found' });

    const {
      name,
      category,
      subcategory,
      description,
      ingredients,
      howToUse,
      imageUrl,
      price,
      mrp,
      quantity,
      unit,
      stockCount,
      available,
    } = req.body || {};

    if (name !== undefined && String(name).trim()) {
      product.productName = String(name).trim();
    }
    if (category !== undefined) {
      const catId = category ? await resolveCategoryId(category) : null;
      if (category && !catId) return res.status(400).json({ error: 'Invalid category' });
      product.category = catId;
    }
    if (subcategory !== undefined) {
      product.subcategory = subcategory
        ? await resolveSubcategoryId(subcategory, product.category)
        : null;
    }
    if (description !== undefined) product.description = String(description).trim();
    if (ingredients !== undefined) product.ingredients = String(ingredients).trim();
    if (howToUse !== undefined) product.howToUse = String(howToUse).trim();
    if (available !== undefined) product.available = Boolean(available);
    if (imageUrl !== undefined) {
      const trimmed = String(imageUrl).trim();
      product.imgurls = trimmed ? [trimmed, ...(product.imgurls || []).slice(1)] : [];
    }

    if (price !== undefined || mrp !== undefined || quantity !== undefined || unit !== undefined) {
      const existingPrimary = (product.pricings && product.pricings[0]) || {};
      const updatedPrimary = buildPricingRow(
        {
          quantity: quantity ?? existingPrimary.quantity ?? 50,
          unit: unit ?? existingPrimary.unit ?? 'ml',
          mrp: mrp ?? existingPrimary.price ?? price,
          finalPrice: price ?? existingPrimary.finalPrice ?? mrp,
          stockCount: stockCount ?? existingPrimary.stockCount ?? 50,
        },
        product.pid || String(product._id)
      );
      product.pricings = [updatedPrimary, ...(product.pricings || []).slice(1)];
    }

    product.updatedDate = new Date();
    await product.save();
    res.json(shapeProduct(product));
  } catch (err) {
    next(err);
  }
});

/** DELETE /api/products/:id — admin only: delete a product. */
router.delete('/:id', requireAuth, requireAdmin, async (req, res, next) => {
  try {
    const { id } = req.params;
    const deleted = await Product.findOneAndDelete(
      isObjectId(id) ? { $or: [{ pid: id }, { _id: id }] } : { pid: id }
    );
    if (!deleted) return res.status(404).json({ error: 'Product not found' });
    res.json({ ok: true, id: deleted.pid || String(deleted._id) });
  } catch (err) {
    next(err);
  }
});

/** Escapes user input before using it inside a RegExp. */
function escapeRegex(value) {
  return String(value).replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

export default router;
