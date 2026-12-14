<?php

declare(strict_types=1);

namespace App\Core;

/**
 * Validasi sederhana. Contoh aturan:
 *   ['PositionID' => 'required|max:16', 'EmailAddress' => 'email|max:50']
 * Aturan yang didukung: required, max:n, email, date, numeric, min:n.
 */
class Validator
{
    /**
     * @param array<string, mixed>  $data
     * @param array<string, string> $rules
     * @return array<string, string> error per field
     */
    public static function validate(array $data, array $rules): array
    {
        $errors = [];

        foreach ($rules as $field => $ruleText) {
            $value = $data[$field] ?? null;
            $empty = $value === null || $value === '';

            foreach (explode('|', $ruleText) as $rule) {
                $parts = explode(':', $rule);
                $name = $parts[0];
                $param = $parts[1] ?? null;

                if ($name === 'required' && $empty) {
                    $errors[$field] = "$field wajib diisi.";
                    break;
                }
                if ($empty) {
                    continue;
                }

                if ($name === 'max' && strlen((string) $value) > (int) $param) {
                    $errors[$field] = "$field maksimal $param karakter.";
                } elseif ($name === 'email' && !filter_var($value, FILTER_VALIDATE_EMAIL)) {
                    $errors[$field] = "$field bukan email yang valid.";
                } elseif ($name === 'date' && !preg_match('/^\d{4}-\d{2}-\d{2}$/', (string) $value)) {
                    $errors[$field] = "$field harus format YYYY-MM-DD.";
                } elseif ($name === 'numeric' && !is_numeric($value)) {
                    $errors[$field] = "$field harus angka.";
                } elseif ($name === 'min' && is_numeric($value) && $value < $param) {
                    $errors[$field] = "$field minimal $param.";
                }

                if (isset($errors[$field])) {
                    break;
                }
            }
        }

        return $errors;
    }
}
