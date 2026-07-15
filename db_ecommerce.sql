-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Waktu pembuatan: 14 Jan 2026 pada 05.49
-- Versi server: 10.4.32-MariaDB
-- Versi PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `db_ecommerce`
--

-- --------------------------------------------------------

--
-- Struktur dari tabel `cart`
--

CREATE TABLE `cart` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- --------------------------------------------------------

--
-- Struktur dari tabel `orders`
--

CREATE TABLE `orders` (
  `id` int(11) NOT NULL,
  `order_id` varchar(100) NOT NULL,
  `user_id` int(11) NOT NULL,
  `total_amount` int(11) NOT NULL,
  `status` varchar(50) DEFAULT 'pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `orders`
--

INSERT INTO `orders` (`id`, `order_id`, `user_id`, `total_amount`, `status`, `created_at`) VALUES
(4, 'ORDER-1768364303-11-b37b76', 11, 14000000, 'pending', '2026-01-14 04:18:24'),
(5, 'ORDER-1768364975-11-f69b66', 11, 14000000, 'pending', '2026-01-14 04:29:37');

-- --------------------------------------------------------

--
-- Struktur dari tabel `order_items`
--

CREATE TABLE `order_items` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) NOT NULL,
  `price` double NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `order_items`
--

INSERT INTO `order_items` (`id`, `order_id`, `product_id`, `quantity`, `price`) VALUES
(1, 4, 1, 1, 14000000),
(2, 5, 1, 1, 14000000);

-- --------------------------------------------------------

--
-- Struktur dari tabel `payments`
--

CREATE TABLE `payments` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `xendit_invoice_id` varchar(255) NOT NULL,
  `invoice_url` text NOT NULL,
  `status` varchar(50) NOT NULL,
  `paid_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `payments`
--

INSERT INTO `payments` (`id`, `order_id`, `xendit_invoice_id`, `invoice_url`, `status`, `paid_at`, `created_at`) VALUES
(1, 4, '696719115f8a003a73c3b113', 'https://checkout-staging.xendit.co/web/696719115f8a003a73c3b113', 'PENDING', NULL, '2026-01-14 04:18:24'),
(2, 5, '69671bb1e21c8433f09612cf', 'https://checkout-staging.xendit.co/web/69671bb1e21c8433f09612cf', 'PENDING', NULL, '2026-01-14 04:29:37');

-- --------------------------------------------------------

--
-- Struktur dari tabel `product_items`
--

CREATE TABLE `product_items` (
  `id` int(11) NOT NULL,
  `name` varchar(40) NOT NULL,
  `price` double NOT NULL,
  `promo` double NOT NULL,
  `description` varchar(150) NOT NULL,
  `images` varchar(255) NOT NULL,
  `stock` int(11) NOT NULL,
  `vendors` varchar(30) NOT NULL,
  `category` varchar(30) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data untuk tabel `product_items`
--

INSERT INTO `product_items` (`id`, `name`, `price`, `promo`, `description`, `images`, `stock`, `vendors`, `category`) VALUES
(1, 'Lenovo LOQ ', 14125000, 14000000, 'Laptop Gaming Modern', 'https://down-id.img.susercontent.com/file/id-11134207-7ra0g-mc8xq3u35yvye0@resize_w900_nl.webp', 23, 'Lenovo', 'electronic'),
(2, 'Victus Laptop Gaming HP', 12500000, 12100000, 'Laptop Gaming HP AMD Ryzen 7 NVIDIA', 'https://down-id.img.susercontent.com/file/id-11134207-81ztc-meqtsfr09jpibb.webp', 15, 'Samsung', 'electronic'),
(3, 'TV LG Smart TV 4K 65 inci QNED82 AI 2025', 12750000, 12000000, 'Smart TV', 'https://down-id.img.susercontent.com/file/id-11134207-82250-mivgxbrml0jrf5.webp', 8, 'LG', 'electronic'),
(4, 'Kamera Canon', 11599000, 11500000, 'Kamera DSLR', 'https://down-id.img.susercontent.com/file/id-11134207-7qul1-lgm02isprp9v2c@resize_w900_nl.webp', 6, 'Canon', 'electronic'),
(5, 'Headset Sony', 550000, 500000, 'Headset bluetooth', 'https://down-id.img.susercontent.com/file/sg-11134201-7rdwu-md4orndpqdie57@resize_w900_nl.webp', 20, 'Sony', 'electronic'),
(6, 'Speaker JBL', 430000, 400000, 'Speaker portable', 'https://down-id.img.susercontent.com/file/sg-11134201-822za-micewi34ivifd0.webp', 12, 'JBL', 'electronic'),
(7, 'Kaos Pria Hitam', 99900, 99000, 'No Void Minds FORMLOCK Boxy Fit T-Shirt', 'https://down-id.img.susercontent.com/file/id-11134207-82250-mi2kwopf5ou965@resize_w900_nl.webp', 30, 'H&M', 'baju pria'),
(8, 'Kemeja Pria', 150000, 129900, 'Kemeja formal', 'https://down-id.img.susercontent.com/file/id-11134207-82252-micotzbylatdb2.webp', 25, 'Zara', 'baju pria'),
(9, 'Jaket Hoodie', 255000, 225000, 'Hoodie pria', 'https://down-id.img.susercontent.com/file/sg-11134201-7rd4w-luh8tgru7v7i28@resize_w900_nl.webp', 20, 'Uniqlo', 'baju pria'),
(10, 'Kaos Panjang Pria', 62000, 50000, 'Kaos Panjang Nyaman', 'https://down-id.img.susercontent.com/file/id-11134207-7ras8-m3c0wfpfoqu4c4@resize_w900_nl.webp', 18, 'QIRGO', 'baju pria'),
(11, 'Sweater Pria', 175000, 159000, 'Sweater hangat', 'https://down-id.img.susercontent.com/file/sg-11134201-7ra1w-m51cfuuynm6vf8@resize_w900_nl.webp', 15, 'polo', 'baju pria'),
(12, 'Rompi Pria', 350000, 300000, 'Confused Vest Rodf Rompi Puffer Motor Anti Angin', 'https://down-id.img.susercontent.com/file/id-11134207-7rash-m3rcd0pbdt3z72@resize_w900_nl.webp', 12, 'Nevada', 'baju pria'),
(13, 'Blouse Wanita Puppies', 499000, 450000, 'Hush Puppies Kemeja Wanita Clarity Puff Sage', 'https://down-id.img.susercontent.com/file/id-11134201-7rbk1-m7g0pixrhmmca6@resize_w900_nl.webp', 25, 'Zara', 'baju wanita'),
(14, 'Dress Wanita', 300000, 280000, 'Susana ID Dress Fairy Bordir Emroidery Korean Style D146', 'https://down-id.img.susercontent.com/file/id-11134207-7rasg-m44b2vdbr4u219.webp', 10, 'H&M', 'baju wanita'),
(15, 'Cardigan Wanita APPAREL', 129000, 99000, 'Cardigan wanita', 'https://down-id.img.susercontent.com/file/id-11134207-7r98w-lsn0ex7rl1ot53.webp', 20, 'Uniqlo', 'baju wanita'),
(16, 'Rok Panjang Levis', 225000, 199000, 'Rok wanita', 'https://down-id.img.susercontent.com/file/id-11134207-7rbk2-m7x1lr4dtzz2f9.webp', 18, 'Nevada', 'baju wanita'),
(17, 'Kaos Wanita', 100000, 62000, 'Kaos basic', 'https://down-id.img.susercontent.com/file/id-11134207-7r98v-lzsqt04yf6f982@resize_w900_nl.webp', 30, 'Pull&Bear', 'baju wanita'),
(18, 'Kemeja Wanita', 170000, 160000, 'Kemeja formal', 'https://down-id.img.susercontent.com/file/77865e54a3bdf771433fcf8d73d040bd.webp', 14, 'Zara', 'baju wanita'),
(19, 'Sepatu Sneakers Pria', 549000, 350000, 'Sneakers casual', 'https://down-id.img.susercontent.com/file/id-11134207-7r990-llxbknsflcwcac@resize_w900_nl.webp', 20, 'Nike', 'sepatu pria'),
(20, 'Sepatu Formal Pria', 200000, 189000, 'Sepatu kerja', 'https://down-id.img.susercontent.com/file/id-11134207-7ra0p-mbltutdtv3cd2d.webp', 12, 'Bata', 'sepatu pria'),
(21, 'Sepatu Running', 500000, 480000, 'Sepatu olahraga', 'https://down-id.img.susercontent.com/file/sg-11134201-821f6-mh22xozwt2x663.webp', 15, 'Adidas', 'sepatu pria'),
(22, 'Sepatu Boots', 450000, 430000, 'Boots pria', 'https://down-id.img.susercontent.com/file/id-11134207-7ra0t-mcydhgxv065392.webp', 10, 'Timberland', 'sepatu pria'),
(23, 'Sandal Pria', 175000, 145000, 'Sandal santai', 'https://down-id.img.susercontent.com/file/id-11134211-8224q-mj2e7hz8f4e99a.webp', 25, 'Eiger', 'sepatu pria'),
(24, 'Slip On Pria', 300000, 290000, 'Slip on', 'https://down-id.img.susercontent.com/file/752b3c92260d0fe4ededdc9965c5f4a8@resize_w900_nl.webp', 18, 'Vans', 'sepatu pria'),
(25, 'Sepatu Pantofel', 250000, 222000, 'Heels wanita', 'https://down-id.img.susercontent.com/file/id-11134207-81ztd-mep9mhbi9z4438.webp', 10, 'VIVI NICI', 'sepatu wanita'),
(26, 'Flat Shoes', 250000, 167000, 'Sepatu datar', 'https://down-id.img.susercontent.com/file/id-11134207-8224z-mijy2sxuavifd6.webp', 20, 'Payless', 'sepatu wanita'),
(27, 'Sneakers Wanita', 320000, 300000, 'Sneakers casual', 'https://down-id.img.susercontent.com/file/id-11134207-7rbk0-m8u1rxmvq4k2ac.webp', 22, 'Adidas', 'sepatu wanita'),
(28, 'Wedges', 300000, 280000, 'Wedges wanita', 'wedges.jpg', 15, 'Nevada', 'sepatu wanita'),
(29, 'Sandal Wanita', 145000, 132000, 'Sandal wanita', 'https://down-id.img.susercontent.com/file/id-11134207-7rbk7-maebb091ma4886.webp', 25, 'Hush Puppies', 'sepatu wanita'),
(30, 'Boots Wanita', 420000, 400000, 'Boots stylish', 'https://down-id.img.susercontent.com/file/id-11134207-7ra0t-mdlnklg21nyma5.webp', 50, 'Stradivarius', 'sepatu wanita');

-- --------------------------------------------------------

--
-- Struktur dari tabel `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data untuk tabel `users`
--

INSERT INTO `users` (`id`, `username`, `email`, `password`, `created_at`) VALUES
(1, 'jon', 'jon@gmail.com', '$2y$10$YsbjV.KSPvEK6T5iih3KeOMkjo4EIyL7CGJQ.h51mZ6VdwROvBl5m', '2026-01-13 21:13:03'),
(2, 'dina', 'dina@gmail.com', '$2y$10$3Jt2EnpN/RmiLkNW0fuMdO2ogjfVarCm581xti.Xe0DR1oNUgLdou', '2026-01-14 02:40:04'),
(11, 'rika', 'rika@gmail.com', '$2y$10$9pjQQG9bQ2wT50HLYcQ.tegZpmaqJ8CaC.yookH/6Teff0DF4Oey2', '2026-01-14 04:12:11');

--
-- Indexes for dumped tables
--

--
-- Indeks untuk tabel `cart`
--
ALTER TABLE `cart`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id_idx` (`user_id`),
  ADD KEY `product_id_idx` (`product_id`);

--
-- Indeks untuk tabel `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `order_id` (`order_id`),
  ADD KEY `user_id_idx` (`user_id`),
  ADD KEY `order_id_idx` (`order_id`);

--
-- Indeks untuk tabel `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `payments`
--
ALTER TABLE `payments`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `product_items`
--
ALTER TABLE `product_items`
  ADD PRIMARY KEY (`id`);

--
-- Indeks untuk tabel `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`),
  ADD KEY `email_idx` (`email`);

--
-- AUTO_INCREMENT untuk tabel yang dibuang
--

--
-- AUTO_INCREMENT untuk tabel `cart`
--
ALTER TABLE `cart`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `orders`
--
ALTER TABLE `orders`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT untuk tabel `order_items`
--
ALTER TABLE `order_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `payments`
--
ALTER TABLE `payments`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT untuk tabel `product_items`
--
ALTER TABLE `product_items`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT untuk tabel `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=12;

--
-- Ketidakleluasaan untuk tabel pelimpahan (Dumped Tables)
--

--
-- Ketidakleluasaan untuk tabel `cart`
--
ALTER TABLE `cart`
  ADD CONSTRAINT `cart_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `cart_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `product_items` (`id`) ON DELETE CASCADE;

--
-- Ketidakleluasaan untuk tabel `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
