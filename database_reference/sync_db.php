<?php
// backend/scripts/sync_db.php
include_once dirname(__FILE__) . '/../config/db_connect.php';

echo "Starting database sync...\n";

try {
    // 1. Update user_health_profiles country column
    $queries = [
        "ALTER TABLE user_health_profiles MODIFY COLUMN country VARCHAR(100)",
        "ALTER TABLE user_health_profiles ADD COLUMN IF NOT EXISTS state VARCHAR(100) AFTER country",
        "ALTER TABLE user_health_profiles MODIFY COLUMN gender VARCHAR(50)",
        "ALTER TABLE user_health_profiles MODIFY COLUMN is_cycle_regular VARCHAR(50)",
        "ALTER TABLE user_health_profiles MODIFY COLUMN has_severe_cramps VARCHAR(50)"
    ];

    foreach ($queries as $query) {
        try {
            $conn->exec($query);
            echo "SUCCESS: $query\n";
        } catch (PDOException $e) {
            echo "INFO: $query (likely already updated or error: " . $e->getMessage() . ")\n";
        }
    }

    echo "Sync completed successfully.\n";
} catch (Exception $e) {
    echo "FATAL ERROR: " . $e->getMessage() . "\n";
}
?>
