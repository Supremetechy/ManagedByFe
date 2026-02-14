const Tenant = require('../models/Tenant');
const Property = require('../models/Property');

// @desc    Get all tenants
// @route   GET /api/tenants
// @access  Private
exports.getTenants = async (req, res, next) => {
  try {
    // Get properties owned by user
    const properties = await Property.find({ owner: req.user.id }).select('_id');
    const propertyIds = properties.map(p => p._id);

    // Find tenants in user's properties
    const query = req.query.propertyId 
      ? { property: req.query.propertyId }
      : { property: { $in: propertyIds } };

    const tenants = await Tenant.find(query).populate('property', 'name address').sort('-createdAt');

    res.status(200).json({
      success: true,
      count: tenants.length,
      data: tenants,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Get single tenant
// @route   GET /api/tenants/:id
// @access  Private
exports.getTenant = async (req, res, next) => {
  try {
    const tenant = await Tenant.findById(req.params.id).populate('property');

    if (!tenant) {
      return res.status(404).json({ message: 'Tenant not found' });
    }

    // Make sure user owns the property
    const property = await Property.findById(tenant.property);
    if (property.owner.toString() !== req.user.id && req.user.role !== 'admin') {
      return res.status(401).json({ message: 'Not authorized' });
    }

    res.status(200).json({
      success: true,
      data: tenant,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Create new tenant
// @route   POST /api/tenants
// @access  Private
exports.createTenant = async (req, res, next) => {
  try {
    // Verify property ownership
    const property = await Property.findById(req.body.property);
    if (!property) {
      return res.status(404).json({ message: 'Property not found' });
    }
    if (property.owner.toString() !== req.user.id && req.user.role !== 'admin') {
      return res.status(401).json({ message: 'Not authorized' });
    }

    const tenant = await Tenant.create(req.body);

    // Update property occupied status
    property.isOccupied = true;
    await property.save();

    res.status(201).json({
      success: true,
      data: tenant,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Update tenant
// @route   PUT /api/tenants/:id
// @access  Private
exports.updateTenant = async (req, res, next) => {
  try {
    let tenant = await Tenant.findById(req.params.id);

    if (!tenant) {
      return res.status(404).json({ message: 'Tenant not found' });
    }

    // Make sure user owns the property
    const property = await Property.findById(tenant.property);
    if (property.owner.toString() !== req.user.id && req.user.role !== 'admin') {
      return res.status(401).json({ message: 'Not authorized' });
    }

    tenant = await Tenant.findByIdAndUpdate(req.params.id, req.body, {
      new: true,
      runValidators: true,
    });

    res.status(200).json({
      success: true,
      data: tenant,
    });
  } catch (error) {
    next(error);
  }
};

// @desc    Delete tenant
// @route   DELETE /api/tenants/:id
// @access  Private
exports.deleteTenant = async (req, res, next) => {
  try {
    const tenant = await Tenant.findById(req.params.id);

    if (!tenant) {
      return res.status(404).json({ message: 'Tenant not found' });
    }

    // Make sure user owns the property
    const property = await Property.findById(tenant.property);
    if (property.owner.toString() !== req.user.id && req.user.role !== 'admin') {
      return res.status(401).json({ message: 'Not authorized' });
    }

    await tenant.deleteOne();

    // Check if property still has tenants
    const remainingTenants = await Tenant.countDocuments({ property: property._id });
    if (remainingTenants === 0) {
      property.isOccupied = false;
      await property.save();
    }

    res.status(200).json({
      success: true,
      data: {},
    });
  } catch (error) {
    next(error);
  }
};
