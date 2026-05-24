const express = require('express');

module.exports = function createPlaceholder(moduleName) {
  const router = express.Router();
  router.use((req, res) => {
    res.status(501).json({
      message: `${moduleName} routes are not implemented yet.`,
      module: moduleName
    });
  });
  return router;
};
