<?php
declare(strict_types = 1);
use chillerlan\QRCode\QRCode;
use chillerlan\QRCode\QROptions;
use chillerlan\QRCode\Output\QRGdImagePNG;
use chillerlan\QRCode\Output\QROutputInterface;
function qrPng(string $token): string {
    $options = new QROptions(['outputType' => QROutputInterface::CUSTOM,
        'outputInterface' => QRGdImagePNG::class, 'outputBase64' => false, 'scale' => 8]);
    return (new QRCode($options))->render($token);
}
