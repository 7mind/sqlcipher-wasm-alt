#include <iostream>
#include <fstream>
#include <sstream>
#include <vector>
#include <string>
#include <cstring>
#include "../build/sqlcipher/sqlite3.h"

// Simple base64 encoding
static const char* base64_chars =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    "abcdefghijklmnopqrstuvwxyz"
    "0123456789+/";

std::string base64_encode(const unsigned char* data, size_t length) {
    std::string ret;
    int i = 0;
    int j = 0;
    unsigned char char_array_3[3];
    unsigned char char_array_4[4];

    while (length--) {
        char_array_3[i++] = *(data++);
        if (i == 3) {
            char_array_4[0] = (char_array_3[0] & 0xfc) >> 2;
            char_array_4[1] = ((char_array_3[0] & 0x03) << 4) + ((char_array_3[1] & 0xf0) >> 4);
            char_array_4[2] = ((char_array_3[1] & 0x0f) << 2) + ((char_array_3[2] & 0xc0) >> 6);
            char_array_4[3] = char_array_3[2] & 0x3f;

            for(i = 0; (i <4) ; i++)
                ret += base64_chars[char_array_4[i]];
            i = 0;
        }
    }

    if (i) {
        for(j = i; j < 3; j++)
            char_array_3[j] = '\0';

        char_array_4[0] = (char_array_3[0] & 0xfc) >> 2;
        char_array_4[1] = ((char_array_3[0] & 0x03) << 4) + ((char_array_3[1] & 0xf0) >> 4);
        char_array_4[2] = ((char_array_3[1] & 0x0f) << 2) + ((char_array_3[2] & 0xc0) >> 6);

        for (j = 0; (j < i + 1); j++)
            ret += base64_chars[char_array_4[j]];

        while((i++ < 3))
            ret += '=';
    }

    return ret;
}

int main() {
    const char* dbPath = "test/encrypted.db";
    const char* password = "test_password_123";
    sqlite3* db = nullptr;
    char* errMsg = nullptr;
    int rc;

    // Remove old database if it exists
    std::remove(dbPath);

    std::cout << "Creating encrypted database..." << std::endl;

    // Open database
    rc = sqlite3_open(dbPath, &db);
    if (rc != SQLITE_OK) {
        std::cerr << "Cannot open database: " << sqlite3_errmsg(db) << std::endl;
        return 1;
    }

    // Set the encryption key
    std::cout << "Setting encryption key..." << std::endl;
    rc = sqlite3_exec(db, ("PRAGMA key = '" + std::string(password) + "';").c_str(), nullptr, nullptr, &errMsg);
    if (rc != SQLITE_OK) {
        std::cerr << "Failed to set key: " << errMsg << std::endl;
        sqlite3_free(errMsg);
        sqlite3_close(db);
        return 1;
    }

    // Create a table
    std::cout << "Creating table..." << std::endl;
    const char* createTableSQL =
        "CREATE TABLE users ("
        "id INTEGER PRIMARY KEY AUTOINCREMENT,"
        "name TEXT NOT NULL,"
        "email TEXT NOT NULL,"
        "age INTEGER"
        ");";

    rc = sqlite3_exec(db, createTableSQL, nullptr, nullptr, &errMsg);
    if (rc != SQLITE_OK) {
        std::cerr << "Failed to create table: " << errMsg << std::endl;
        sqlite3_free(errMsg);
        sqlite3_close(db);
        return 1;
    }

    // Insert test data
    std::cout << "Inserting test data..." << std::endl;
    const char* insertSQL =
        "INSERT INTO users (name, email, age) VALUES "
        "('Alice Johnson', 'alice@example.com', 30),"
        "('Bob Smith', 'bob@example.com', 25),"
        "('Charlie Brown', 'charlie@example.com', 35);";

    rc = sqlite3_exec(db, insertSQL, nullptr, nullptr, &errMsg);
    if (rc != SQLITE_OK) {
        std::cerr << "Failed to insert data: " << errMsg << std::endl;
        sqlite3_free(errMsg);
        sqlite3_close(db);
        return 1;
    }

    // Close database
    std::cout << "Closing database..." << std::endl;
    sqlite3_close(db);

    // Read the database file
    std::cout << "Reading database file..." << std::endl;
    std::ifstream file(dbPath, std::ios::binary);
    if (!file) {
        std::cerr << "Cannot open database file for reading" << std::endl;
        return 1;
    }

    std::vector<unsigned char> buffer((std::istreambuf_iterator<char>(file)),
                                       std::istreambuf_iterator<char>());
    file.close();

    std::cout << "Database file size: " << buffer.size() << " bytes" << std::endl;

    // Encode to base64
    std::cout << "Encoding to base64..." << std::endl;
    std::string base64Data = base64_encode(buffer.data(), buffer.size());

    // Save base64 to file
    const char* base64Path = "test/encrypted_db_base64.txt";
    std::ofstream outFile(base64Path);
    if (!outFile) {
        std::cerr << "Cannot open output file" << std::endl;
        return 1;
    }
    outFile << base64Data;
    outFile.close();

    std::cout << "Base64 encoded database saved to: " << base64Path << std::endl;
    std::cout << "Base64 length: " << base64Data.length() << " characters" << std::endl;
    std::cout << "Password: " << password << std::endl;

    return 0;
}
