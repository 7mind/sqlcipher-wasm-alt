#include <emscripten/emscripten.h>
#include <emscripten/bind.h>
#include <emscripten/val.h>
#include <string>
#include <vector>
#include <cstring>
#include <fstream>
#include "../build/sqlcipher/sqlite3.h"

using namespace emscripten;

// Base64 decoding
static const std::string base64_chars =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZ"
    "abcdefghijklmnopqrstuvwxyz"
    "0123456789+/";

static inline bool is_base64(unsigned char c) {
    return (isalnum(c) || (c == '+') || (c == '/'));
}

std::vector<unsigned char> base64_decode(std::string const& encoded_string) {
    int in_len = encoded_string.size();
    int i = 0;
    int j = 0;
    int in_ = 0;
    unsigned char char_array_4[4], char_array_3[3];
    std::vector<unsigned char> ret;

    while (in_len-- && (encoded_string[in_] != '=') && is_base64(encoded_string[in_])) {
        char_array_4[i++] = encoded_string[in_]; in_++;
        if (i == 4) {
            for (i = 0; i < 4; i++)
                char_array_4[i] = base64_chars.find(char_array_4[i]);

            char_array_3[0] = (char_array_4[0] << 2) + ((char_array_4[1] & 0x30) >> 4);
            char_array_3[1] = ((char_array_4[1] & 0xf) << 4) + ((char_array_4[2] & 0x3c) >> 2);
            char_array_3[2] = ((char_array_4[2] & 0x3) << 6) + char_array_4[3];

            for (i = 0; (i < 3); i++)
                ret.push_back(char_array_3[i]);
            i = 0;
        }
    }

    if (i) {
        for (j = i; j < 4; j++)
            char_array_4[j] = 0;

        for (j = 0; j < 4; j++)
            char_array_4[j] = base64_chars.find(char_array_4[j]);

        char_array_3[0] = (char_array_4[0] << 2) + ((char_array_4[1] & 0x30) >> 4);
        char_array_3[1] = ((char_array_4[1] & 0xf) << 4) + ((char_array_4[2] & 0x3c) >> 2);
        char_array_3[2] = ((char_array_4[2] & 0x3) << 6) + char_array_4[3];

        for (j = 0; (j < i - 1); j++) ret.push_back(char_array_3[j]);
    }

    return ret;
}

class SQLCipherDB {
private:
    sqlite3* db;
    std::string lastError;

public:
    SQLCipherDB() : db(nullptr) {}

    ~SQLCipherDB() {
        if (db) {
            sqlite3_close(db);
        }
    }

    bool openFromBase64(const std::string& base64Data, const std::string& password) {
        // Decode base64
        std::vector<unsigned char> dbData = base64_decode(base64Data);

        if (dbData.empty()) {
            lastError = "Failed to decode base64 data";
            return false;
        }

        // Write to temporary file path in MEMFS
        std::string tempPath = "/tmp_encrypted_db.db";

        // Write the decoded data to a file in the virtual filesystem
        std::ofstream outFile(tempPath, std::ios::binary);
        if (!outFile) {
            lastError = "Failed to create temporary file";
            return false;
        }
        outFile.write(reinterpret_cast<const char*>(dbData.data()), dbData.size());
        outFile.close();

        // Open the database file
        int rc = sqlite3_open(tempPath.c_str(), &db);
        if (rc != SQLITE_OK) {
            lastError = std::string("Cannot open database file: ") + sqlite3_errmsg(db);
            return false;
        }

        // Set the encryption key
        std::string keyPragma = "PRAGMA key = '" + password + "';";
        char* errMsg = nullptr;
        rc = sqlite3_exec(db, keyPragma.c_str(), nullptr, nullptr, &errMsg);
        if (rc != SQLITE_OK) {
            lastError = std::string("Failed to set key: ") + (errMsg ? errMsg : "unknown error");
            if (errMsg) sqlite3_free(errMsg);
            return false;
        }

        // Try to access the database to verify it's decrypted correctly
        sqlite3_stmt* stmt;
        rc = sqlite3_prepare_v2(db, "SELECT name FROM sqlite_master WHERE type='table'", -1, &stmt, nullptr);
        if (rc != SQLITE_OK) {
            lastError = std::string("Failed to verify database (wrong password?): ") + sqlite3_errmsg(db);
            return false;
        }
        sqlite3_finalize(stmt);

        return true;
    }

    std::string query(const std::string& sql) {
        if (!db) {
            return "{\"error\": \"Database not open\"}";
        }

        sqlite3_stmt* stmt;
        int rc = sqlite3_prepare_v2(db, sql.c_str(), -1, &stmt, nullptr);

        if (rc != SQLITE_OK) {
            std::string error = "{\"error\": \"" + std::string(sqlite3_errmsg(db)) + "\"}";
            return error;
        }

        // Build JSON result
        std::string result = "[";
        bool first = true;

        while ((rc = sqlite3_step(stmt)) == SQLITE_ROW) {
            if (!first) result += ",";
            first = false;

            result += "{";
            int colCount = sqlite3_column_count(stmt);
            for (int i = 0; i < colCount; i++) {
                if (i > 0) result += ",";

                const char* colName = sqlite3_column_name(stmt, i);
                result += "\"" + std::string(colName) + "\":";

                int colType = sqlite3_column_type(stmt, i);
                switch (colType) {
                    case SQLITE_INTEGER:
                        result += std::to_string(sqlite3_column_int64(stmt, i));
                        break;
                    case SQLITE_FLOAT:
                        result += std::to_string(sqlite3_column_double(stmt, i));
                        break;
                    case SQLITE_TEXT: {
                        const char* text = (const char*)sqlite3_column_text(stmt, i);
                        result += "\"" + std::string(text ? text : "") + "\"";
                        break;
                    }
                    case SQLITE_NULL:
                        result += "null";
                        break;
                    default:
                        result += "null";
                }
            }
            result += "}";
        }

        result += "]";
        sqlite3_finalize(stmt);

        if (rc != SQLITE_DONE) {
            return "{\"error\": \"" + std::string(sqlite3_errmsg(db)) + "\"}";
        }

        return result;
    }

    std::string getLastError() const {
        return lastError;
    }
};

// Embind bindings
EMSCRIPTEN_BINDINGS(sqlcipher_module) {
    class_<SQLCipherDB>("SQLCipherDB")
        .constructor()
        .function("openFromBase64", &SQLCipherDB::openFromBase64)
        .function("query", &SQLCipherDB::query)
        .function("getLastError", &SQLCipherDB::getLastError);
}
