<?php
// Header JSON response
header("Content-Type: application/json");

// Ambil input JSON
$data = json_decode(file_get_contents("php://input"));

// Ambil data user
$users = json_decode(file_get_contents("users.json"), true);

// Cek kredensial
foreach ($users as $user) {
    if ($user['username'] === $data->username && $user['password'] === $data->password) {
        // Jika cocok, buat token sederhana (contoh saja, jangan gunakan di produksi)
        $token = bin2hex(random_bytes(16));
        echo json_encode([
            "status" => "success",
            "message" => "Login berhasil.",
            "token" => $token
        ]);
        exit;
    }
}

// Jika tidak cocok
http_response_code(401);
echo json_encode([
    "status" => "error",
    "message" => "Username atau password salah."
]);
