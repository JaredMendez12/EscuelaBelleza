<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'status' => 'AX Backend API is running',
        'message' => 'This is a pure API. No web pages are served here.'
    ]);
});
