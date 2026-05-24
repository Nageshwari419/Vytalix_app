const crypto = require('crypto');

function cleanValue(value) {
  if (value === '' || value === 'null' || value === 'undefined') {
    return null;
  }
  return value;
}

function truthyBoolean(value) {
  if (value === undefined || value === null) {
    return false;
  }
  if (typeof value === 'string') {
    const normalized = value.trim().toLowerCase();
    return ['true', '1', 'yes', 'y', 'on'].includes(normalized);
  }
  return Boolean(value);
}

function normalizeEmail(value) {
  if (!value) return '';
  return value.trim().toLowerCase();
}

module.exports = {
  cleanValue,
  truthyBoolean,
  normalizeEmail
};
