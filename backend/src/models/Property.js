const mongoose = require('mongoose');

const propertySchema = new mongoose.Schema({
  name: {
    type: String,
    required: [true, 'Property name is required'],
    trim: true,
  },
  address: {
    type: String,
    required: [true, 'Address is required'],
    trim: true,
  },
  city: {
    type: String,
    required: [true, 'City is required'],
    trim: true,
  },
  state: {
    type: String,
    required: [true, 'State is required'],
    trim: true,
  },
  zipCode: {
    type: String,
    required: [true, 'Zip code is required'],
    trim: true,
  },
  propertyType: {
    type: String,
    required: [true, 'Property type is required'],
    enum: ['Apartment', 'House', 'Condo', 'Townhouse', 'Commercial', 'Studio'],
  },
  numberOfUnits: {
    type: Number,
    required: [true, 'Number of units is required'],
    min: [1, 'Must have at least 1 unit'],
  },
  squareFeet: {
    type: Number,
    min: [0, 'Square feet cannot be negative'],
  },
  bedrooms: {
    type: Number,
    min: [0, 'Bedrooms cannot be negative'],
  },
  bathrooms: {
    type: Number,
    min: [0, 'Bathrooms cannot be negative'],
  },
  monthlyRent: {
    type: Number,
    min: [0, 'Monthly rent cannot be negative'],
  },
  description: {
    type: String,
    trim: true,
  },
  images: [{
    type: String,
  }],
  owner: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true,
  },
  isOccupied: {
    type: Boolean,
    default: false,
  },
}, {
  timestamps: true,
});

// Create virtual for full address
propertySchema.virtual('fullAddress').get(function() {
  return `${this.address}, ${this.city}, ${this.state} ${this.zipCode}`;
});

module.exports = mongoose.model('Property', propertySchema);
