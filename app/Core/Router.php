<?php

declare(strict_types=1);

namespace App\Core;

/**
 * Router minimal: hanya GET (baca) dan POST (tambah/ubah/hapus).
 * Pola mendukung parameter, misalnya /api/karyawan/update/{id}.
 */
final class Router
{
    /** @var array<string, list<array{0: string, 1: array{0: class-string, 1: string}}>> */
    private array $routes = ['GET' => [], 'POST' => []];

    /** @param array{0: class-string, 1: string} $handler */
    public function get(string $pattern, array $handler): void
    {
        $this->routes['GET'][] = [$this->compile($pattern), $handler];
    }

    /** @param array{0: class-string, 1: string} $handler */
    public function post(string $pattern, array $handler): void
    {
        $this->routes['POST'][] = [$this->compile($pattern), $handler];
    }

    public function dispatch(string $method, string $uri): void
    {
        $path = rawurldecode((string) parse_url($uri, PHP_URL_PATH));
        $path = rtrim($path, '/') ?: '/';

        foreach ($this->routes[$method] ?? [] as [$regex, $handler]) {
            if (preg_match($regex, $path, $matches)) {
                $params = array_filter($matches, 'is_string', ARRAY_FILTER_USE_KEY);
                [$class, $action] = $handler;
                (new $class())->{$action}(...array_values($params));
                return;
            }
        }

        if ($this->matchesOtherMethod($method, $path)) {
            Response::error('Method tidak diizinkan.', 405);
        }

        if (str_starts_with($path, '/api/')) {
            Response::error('Endpoint tidak ditemukan.', 404);
        }

        http_response_code(404);
        echo '404 - Halaman tidak ditemukan';
    }

    private function matchesOtherMethod(string $method, string $path): bool
    {
        foreach ($this->routes as $verb => $routes) {
            if ($verb === $method) {
                continue;
            }
            foreach ($routes as [$regex]) {
                if (preg_match($regex, $path)) {
                    return true;
                }
            }
        }

        return false;
    }

    private function compile(string $pattern): string
    {
        $regex = preg_replace('#\{(\w+)\}#', '(?P<$1>[^/]+)', $pattern);

        return '#^' . $regex . '$#';
    }
}
