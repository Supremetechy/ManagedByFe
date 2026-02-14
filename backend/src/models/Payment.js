const mongoose = require('mongoose');

const paymentSchema = new mongoose.Schema({
  tenant: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Tenant',
    required: [true, 'Tenant is required'],
  },
  property: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'Property',
    required: [true, 'Property is required'],
  },
  amount: {
    type: Number,
    required: [true, 'Amount is required'],
    min: [0, 'Amount cannot be negative'],
  },
  paymentType: {
    type: String,
    required: [true, 'Payment type is required'],
    enum: ['Rent', 'Security Deposit', 'Late Fee', 'Maintenance', 'Utilities', 'Other'],
  },
  status: {
    type: String,
    enum: ['Pending', 'Paid', 'Overdue', 'Cancelled'],
    default: 'Pending',
  },
  paymentMethod: {
    type: String,
    enum: ['Cash', 'Check', 'Bank Transfer', 'Credit Card', 'Debit Card', 'Online'],
  },
  dueDate: {
    type: Date,
    required: [true, 'Due date is required'],
  },
  paidDate: {
    type: Date,
  },
  transactionId: {
    type: String,
    trim: true,
  },
  notes: {
    type: String,
    trim: true,
  },
}, {
  timestamps: true,
});

// Virtual for days past due
paymentSchema.virtual('daysPastDue').get(function() {
  if (this.status === 'Paid') return 0;
  const today = new Date();
  if (today > this.dueDate) {
    const diffTime = today - this.dueDate;
    const diffDays = Math.ceil(diffTime / (1000 * 60 * 60 * 24));
    return diffDays;
  }
  return 0;
});

// Update status to Overdue if past due date
paymentSchema.pre('save', function(next) {
  const today = new Date();
  if (this.status === 'Pending' && today > this.dueDate) {
    this.status = 'Overdue';
  }
  if (this.isModified('status') && this.status === 'Paid' && !this.paidDate) {
    this.paidDate = new Date();
  }
  next();
});

module.exports = mongoose.model('Payment', paymentSchema);
