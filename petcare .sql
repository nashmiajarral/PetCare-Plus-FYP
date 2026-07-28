-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Jul 09, 2026 at 09:18 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `petvet1`
--

-- --------------------------------------------------------

--
-- Table structure for table `appointments`
--

CREATE TABLE `appointments` (
  `appointment_id` int(11) NOT NULL,
  `pet_id` int(11) DEFAULT NULL,
  `client_id` int(11) DEFAULT NULL,
  `doctor_id` int(11) DEFAULT NULL,
  `appointment_date` date DEFAULT NULL,
  `appointment_time` time DEFAULT NULL,
  `status` enum('pending','accepted','rejected','completed') DEFAULT 'pending',
  `created_at` datetime NOT NULL,
  `issue` text DEFAULT NULL,
  `urgency` enum('low','medium','high') DEFAULT NULL,
  `image_path` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `appointments`
--

INSERT INTO `appointments` (`appointment_id`, `pet_id`, `client_id`, `doctor_id`, `appointment_date`, `appointment_time`, `status`, `created_at`, `issue`, `urgency`, `image_path`) VALUES
(44, 4, 53, 52, '2026-05-23', '23:15:00', 'completed', '2026-05-23 17:15:57', 'vomit', 'medium', 'blob:http://localhost:52458/31c34be0-2a9e-4feb-9311-fb7b06fe6fe1'),
(45, 5, 4, 52, '2026-05-28', '23:01:00', 'pending', '2026-05-28 18:01:56', 'tatti lag gayi hai', 'high', 'blob:http://localhost:57879/3de56483-6618-4de3-b6af-ec9155b1bcd3'),
(46, 6, 55, 56, '2026-06-15', '00:13:00', 'completed', '2026-06-14 19:13:21', 'anday nhi deta', 'medium', 'blob:http://localhost:49856/341085df-a9ab-4df8-88dc-b9908172cf48'),
(47, 6, 55, 56, '2026-06-15', '00:42:00', 'completed', '2026-06-14 19:42:46', 'haan', 'high', 'blob:http://localhost:49856/e8223547-31bb-4d72-a320-380ca8ac7d5e'),
(48, 7, 55, 56, '2026-06-17', '00:54:00', 'accepted', '2026-06-16 19:54:23', 'it is not pooping since 2 days', 'high', 'blob:http://localhost:61984/3b285f18-3ee5-4477-a25f-e28b8c6705be'),
(49, 7, 55, 56, '2026-06-17', '01:11:00', 'pending', '2026-06-16 20:11:14', 'adasdasdasdasd', 'low', NULL),
(50, 2, 10, 52, '2026-06-18', '10:00:00', 'pending', '2026-06-16 20:18:31', 'Scratch test JSON', 'medium', NULL),
(51, 2, 10, 52, '2026-06-18', '10:30:00', 'pending', '2026-06-16 20:18:31', 'Scratch test Multipart No Image', 'medium', NULL),
(52, 2, 10, 52, '2026-06-18', '11:00:00', 'pending', '2026-06-16 20:18:38', 'Scratch test Multipart WITH Image', 'medium', 'pet_image_1781928349460.jpg'),
(53, 8, 55, 56, '2026-06-17', '01:22:00', 'accepted', '2026-06-16 20:22:06', 'my dog is vommiting', 'medium', 'pet_image_1781950994470.png'),
(55, 13, 58, 56, '2026-06-17', '02:58:00', 'completed', '2026-06-16 21:58:59', 'there are white spots forming on it', 'high', 'pet_image_1781695805015.jpeg'),
(56, 8, 55, 57, '2026-07-07', '09:00:00', 'pending', '2026-07-07 14:16:36', 'bis', 'medium', NULL),
(58, 6, 55, 56, '2026-07-10', '13:00:00', 'accepted', '2026-07-09 17:04:36', 'adsa', 'high', 'pet_images_1783832303583.jpeg,pet_images_1783892689101.jpeg,pet_images_1784331079057.jpeg,pet_images_1783922106551.jpeg'),
(59, 6, 55, 56, '2026-07-10', '12:00:00', 'accepted', '2026-07-09 17:05:46', 'god', 'high', 'pet_images_1784472593456.jpeg'),
(60, 21, 55, 56, '2026-07-10', '14:00:00', 'accepted', '2026-07-09 17:07:53', 'bbbb', 'medium', 'pet_images_1784230847544.jpeg,pet_images_1784319318950.jpeg,pet_images_1784016603330.jpeg,pet_images_1783661540796.jpeg'),
(61, 6, 55, 56, '2026-07-10', '11:00:00', 'accepted', '2026-07-09 18:01:16', 'gdg', 'high', 'pet_images_1784417384078.jpeg,pet_images_1784128547782.jpeg,pet_images_1784583869726.jpeg,pet_images_1784130598485.jpeg'),
(62, 21, 55, 56, '2026-07-10', '09:00:00', 'completed', '2026-07-09 18:02:26', 'check kar rha h ', 'high', 'pet_images_1783742968060.jpeg,pet_images_1784183080847.jpeg,pet_images_1783793444878.jpeg,pet_images_1783697151792.jpeg');

-- --------------------------------------------------------

--
-- Table structure for table `cart`
--

CREATE TABLE `cart` (
  `cart_id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `product_id` int(11) NOT NULL,
  `quantity` int(11) DEFAULT 1,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `chatbot_logs`
--

CREATE TABLE `chatbot_logs` (
  `chat_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `user_message` text DEFAULT NULL,
  `bot_response` text DEFAULT NULL,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `chat_messages`
--

CREATE TABLE `chat_messages` (
  `id` int(11) NOT NULL,
  `appointment_id` int(11) NOT NULL,
  `sender_id` int(11) NOT NULL,
  `sender_role` enum('client','doctor') NOT NULL,
  `message` text NOT NULL,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `chat_messages`
--

INSERT INTO `chat_messages` (`id`, `appointment_id`, `sender_id`, `sender_role`, `message`, `created_at`) VALUES
(3, 53, 55, 'client', 'hi', '2026-07-07 16:12:02'),
(4, 53, 55, 'client', 'hl', '2026-07-07 16:13:54'),
(5, 53, 56, 'doctor', 'wgs', '2026-07-07 16:15:10'),
(6, 53, 55, 'client', 'a', '2026-07-07 16:22:10'),
(7, 53, 56, 'doctor', ';;', '2026-07-07 16:22:53'),
(8, 53, 55, 'client', 'aa', '2026-07-07 16:25:59'),
(9, 53, 56, 'doctor', '.', '2026-07-07 18:34:30'),
(10, 53, 55, 'client', 'aa', '2026-07-08 07:38:32'),
(11, 53, 55, 'client', 'aa', '2026-07-08 07:51:21'),
(12, 53, 55, 'client', 'a', '2026-07-08 07:52:01'),
(13, 53, 56, 'doctor', 'a', '2026-07-08 07:52:10'),
(14, 53, 55, 'client', 'n', '2026-07-08 08:00:50'),
(15, 53, 55, 'client', 'm', '2026-07-08 08:05:19'),
(16, 53, 56, 'doctor', '/', '2026-07-08 08:05:22'),
(17, 53, 55, 'client', 'Hi', '2026-07-08 14:33:10'),
(18, 53, 55, 'client', 'Hi', '2026-07-09 14:15:37'),
(19, 53, 55, 'client', 'Hi', '2026-07-09 14:16:27'),
(20, 53, 56, 'doctor', 'Vbb', '2026-07-09 14:16:31'),
(21, 53, 56, 'doctor', 'Hi', '2026-07-09 14:18:51'),
(22, 53, 55, 'client', 'as', '2026-07-09 16:39:12');

-- --------------------------------------------------------

--
-- Table structure for table `doctors`
--

CREATE TABLE `doctors` (
  `doctor_id` int(11) NOT NULL,
  `specialization` varchar(100) DEFAULT NULL,
  `license_number` varchar(50) DEFAULT NULL,
  `experience_years` int(11) DEFAULT NULL,
  `availability` text DEFAULT NULL,
  `profile_pic` varchar(255) DEFAULT NULL,
  `degree_pic` varchar(255) DEFAULT NULL,
  `license_pic` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `doctors`
--

INSERT INTO `doctors` (`doctor_id`, `specialization`, `license_number`, `experience_years`, `availability`, `profile_pic`, `degree_pic`, `license_pic`) VALUES
(52, 'vet professional', '4565478', 3, 'Available', 'profile_pic_1779751443920.png', 'degree_pic_1780344740936.png', 'license_pic_1780181791592.png'),
(56, 'vet professional', '696969', 1, '[\"Available\",\"09:00:00\",\"17:00:00\",\"10:00:00\",\"11:00:00\",\"12:00:00\",\"13:00:00\",\"14:00:00\",\"15:00:00\",\"16:00:00\"]', 'profile_pic_1781789020177.jpeg', 'degree_pic_1781962187227.png', 'license_pic_1782315023247.jpg'),
(57, 'vet professional', '852', 2, 'Available', 'profile_pic_1781743151758.JPG', 'degree_pic_1781788048062.JPG', 'license_pic_1782196751661.JPG'),
(61, 'vet', 'BA-1234', 2, 'Available', 'profile_pic_1781686742910.jpg', 'degree_pic_1781686705778.png', 'license_pic_1782112754636.png'),
(65, 'vet', '5441', 12, 'Available', 'profile_pic_1783957727800.jpeg', 'degree_pic_1783900427666.jpeg', 'license_pic_1783844909178.jpeg');

-- --------------------------------------------------------

--
-- Table structure for table `doctor_requests`
--

CREATE TABLE `doctor_requests` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `specialization` varchar(100) NOT NULL,
  `experience` int(11) NOT NULL,
  `description` text DEFAULT NULL,
  `license_number` varchar(100) NOT NULL,
  `status` enum('pending','approved','rejected') DEFAULT 'pending',
  `created_at` datetime NOT NULL,
  `profile_pic` varchar(255) DEFAULT NULL,
  `degree_pic` varchar(255) DEFAULT NULL,
  `license_pic` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `orders`
--

CREATE TABLE `orders` (
  `order_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `total_amount` decimal(10,2) DEFAULT NULL,
  `order_status` enum('placed','packaged','shipped','delivered','cancelled') DEFAULT 'placed',
  `created_at` datetime NOT NULL,
  `address` text DEFAULT NULL,
  `phone` varchar(255) DEFAULT NULL,
  `payment_method` varchar(255) DEFAULT NULL,
  `tracking_number` varchar(255) DEFAULT NULL,
  `estimated_delivery` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `orders`
--

INSERT INTO `orders` (`order_id`, `user_id`, `total_amount`, `order_status`, `created_at`, `address`, `phone`, `payment_method`, `tracking_number`, `estimated_delivery`) VALUES
(21, 10, 500.00, '', '2026-05-23 12:37:51', '45 jubille town', '03456765467', 'Cash on Delivery', 'TRK1779539871892', '2-3 Days'),
(22, 53, 400.00, '', '2026-05-23 17:14:09', '276 b block villa town', '03456578889', 'Cash on Delivery', 'TRK1779556449079', '2-3 Days'),
(23, 4, 1200.00, '', '2026-05-28 18:00:30', 'jahan dil karay', '03095013000', 'Cash on Delivery', 'TRK1779991230420', '2-3 Days'),
(27, 58, 69.95, '', '2026-06-16 22:54:32', 'uol', '03453453770', 'Cash on Delivery', 'TRK1781650472449', '2-3 Days'),
(28, 55, 11.00, 'cancelled', '2026-07-09 18:08:28', 'c', '034534537470asd', 'Cash on Delivery', 'TRK1783620508357', '2-3 Days');

-- --------------------------------------------------------

--
-- Table structure for table `order_items`
--

CREATE TABLE `order_items` (
  `order_item_id` int(11) NOT NULL,
  `order_id` int(11) DEFAULT NULL,
  `product_id` int(11) DEFAULT NULL,
  `quantity` int(11) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `order_items`
--

INSERT INTO `order_items` (`order_item_id`, `order_id`, `product_id`, `quantity`, `price`) VALUES
(21, 21, 8, 1, 500.00),
(22, 22, 8, 1, 400.00),
(23, 23, 8, 3, 400.00),
(27, 27, 13, 1, 69.95),
(28, 28, 18, 1, 11.00);

-- --------------------------------------------------------

--
-- Table structure for table `pets`
--

CREATE TABLE `pets` (
  `pet_id` int(11) NOT NULL,
  `owner_id` int(11) NOT NULL,
  `pet_name` varchar(50) DEFAULT NULL,
  `species` varchar(50) DEFAULT NULL,
  `breed` varchar(50) DEFAULT NULL,
  `age` int(11) DEFAULT NULL,
  `gender` enum('male','female') DEFAULT NULL,
  `weight` decimal(5,2) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `image_url` varchar(255) DEFAULT NULL,
  `status` enum('pending','approved','rejected') DEFAULT 'pending'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `pets`
--

INSERT INTO `pets` (`pet_id`, `owner_id`, `pet_name`, `species`, `breed`, `age`, `gender`, `weight`, `created_at`, `image_url`, `status`) VALUES
(2, 10, 'hummy', 'Bird', 'persian', 4, 'male', 0.00, '2026-05-19 12:11:39', NULL, 'pending'),
(3, 10, 'simba', 'Dog', 'husky', 4, 'female', 3.00, '2026-05-19 17:11:37', NULL, 'pending'),
(4, 53, 'coco', 'Cat', 'persian', 4, 'male', 0.00, '2026-05-23 17:06:25', 'http://localhost:5000/uploads/1779559653013-logo.png', 'pending'),
(5, 4, 'billu', 'Cat', 'billa hai ye', 12, 'male', 0.00, '2026-05-28 18:01:05', 'http://localhost:5000/uploads/1779991344672-icons8-wifi-32.png', 'pending'),
(6, 55, 'chucha', 'Other', 'australlian', 1, 'male', 0.00, '2026-06-14 19:12:47', 'http://localhost:5000/uploads/1781563573755-IMG_4881.JPG', 'approved'),
(7, 55, 'ch', 'Dog', 'gandi', 19, 'male', 0.00, '2026-06-16 19:53:07', 'http://localhost:5000/uploads/1781639599135-uol.png', 'pending'),
(8, 55, 'billu', 'Cat', 'das', 1, 'male', 0.00, '2026-06-16 20:13:15', 'http://localhost:5000/uploads/1781640809791-202606030452575257.jpg', 'pending'),
(9, 10, 'Scratch Test Pet', 'Dog', 'Labrador', 3, 'male', 12.50, '2026-06-16 21:10:22', NULL, 'pending'),
(10, 10, 'Scratch Pet Multipart', 'Cat', 'Persian', 2, 'female', 4.80, '2026-06-16 21:10:50', 'http://localhost:5000/uploads/1781644250974-test_pet_pic.jpg', 'pending'),
(11, 58, 'parrrott', 'Bird', 'ifief', 12, 'female', 22.00, '2026-06-16 21:41:32', 'http://localhost:5000/uploads/1781646092238-IMG_0232.png', 'pending'),
(13, 58, 'dogeshh', 'Dog', 'local', 12, 'male', 0.00, '2026-06-16 21:57:58', 'http://localhost:5000/uploads/1781647094380-202606030452575257.jpg', 'pending'),
(14, 55, 'kalia', 'Dog', 'pata nhi', 4, 'male', 0.00, '2026-06-26 11:02:54', 'http://localhost:5000/uploads/1782471768106-667be0ce-3928-462f-8411-b91fbf1d427a896318537146333865.jpg', 'rejected'),
(20, 64, 'loin', 'Other', 'sada', 1, 'male', 0.00, '2026-07-01 09:48:13', 'http://localhost:5000/uploads/1782899301067-story-bg1.jpg', 'pending'),
(21, 55, 'b', 'Cat', 'vcx', 12, 'female', 31.00, '2026-07-09 17:06:28', 'http://192.168.1.13:5000/uploads/1783616788938-WhatsApp Image 2026-07-08 at 8.02.45 PM.jpeg', 'approved'),
(22, 55, 'look', 'Cat', 'as', 1, 'male', 2.00, '2026-07-09 18:07:36', NULL, 'pending');

-- --------------------------------------------------------

--
-- Table structure for table `pet_medical_records`
--

CREATE TABLE `pet_medical_records` (
  `record_id` int(11) NOT NULL,
  `pet_id` int(11) NOT NULL,
  `diagnosis` text DEFAULT NULL,
  `treatment` text DEFAULT NULL,
  `vaccination_details` text DEFAULT NULL,
  `record_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `prescriptions`
--

CREATE TABLE `prescriptions` (
  `prescription_id` int(11) NOT NULL,
  `appointment_id` int(11) DEFAULT NULL,
  `doctor_id` int(11) DEFAULT NULL,
  `notes` text DEFAULT NULL,
  `file_path` varchar(255) DEFAULT NULL,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `prescriptions`
--

INSERT INTO `prescriptions` (`prescription_id`, `appointment_id`, `doctor_id`, `notes`, `file_path`, `created_at`) VALUES
(10, 44, 52, 'give him tttt medicine', NULL, '2026-05-23 17:16:23'),
(11, 46, 56, 'is ko kaat kai kha jao', NULL, '2026-06-14 19:14:49'),
(13, 55, 56, 'amoxicillen  1 times a day', NULL, '2026-06-16 22:56:49'),
(14, 47, 56, '💊 Medication: df\n⚖️ Dosage: 111\n⏰ Frequency: a\n📝 Directions: dasdadas', NULL, '2026-07-09 16:58:39'),
(15, 62, 56, '💊 Medication: jk\n⚖️ Dosage: hk\n⏰ Frequency: 2\n📝 Directions: hkhj', NULL, '2026-07-09 18:03:18');

-- --------------------------------------------------------

--
-- Table structure for table `products`
--

CREATE TABLE `products` (
  `product_id` int(11) NOT NULL,
  `category_id` int(11) DEFAULT NULL,
  `product_name` varchar(100) DEFAULT NULL,
  `description` text DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `stock` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `image_url` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `products`
--

INSERT INTO `products` (`product_id`, `category_id`, `product_name`, `description`, `price`, `stock`, `created_at`, `image_url`) VALUES
(8, 1, 'cat beans', 'this is best nutritien food for cat', 400.00, 39, '2026-05-22 14:04:26', 'http://localhost:5000/uploads/image_1779710340816.png'),
(11, 1, 'Meals for Mutts Duck & Turkey – Adult Dry Dog Food', 'Crafted in Australia, Meals for Mutts Duck & Turkey is a premium dry food designed for dogs of all breeds and ages, especially those with allergies or sensitive stomachs. This holistic formula is free from grains, gluten, and artificial additives — delivering pure nutrition from whole ingredients your dog’s body can easily absorb.', 36.89, 20, '2026-06-16 22:24:45', 'http://localhost:5000/uploads/image_1781782305720.webp'),
(12, 1, 'Hypro Premium Kangaroo & Turkey Grain-Free Adult Dog Food', 'Australian-made, grain-free nutrition for active and working dogs', 128.38, 0, '2026-06-16 22:25:41', 'http://localhost:5000/uploads/image_1782114957008.webp'),
(13, 1, 'Ivory Coat Grain Free Chicken Stew – Adult Wet Dog Food', 'Sensitive dogs deserve meals that are both nourishing and gentle. Ivory Coat Grain-Free Chicken Stew Adult Wet Dog Food is made with Australian chicken as the #1 ingredient, providing quality protein for lean muscle maintenance and overall health. Blended with vegetables, natural superfoods, and essential vitamins and minerals, this balanced grain-free recipe supports healthy digestion, strong immunity, and a shiny coat. Free from wheat, corn, rice, soy, and artificial additives, it’s a natural way to keep your best mate happy at mealtime.', 69.95, 1, '2026-06-16 22:27:04', 'http://localhost:5000/uploads/image_1782184622975.webp'),
(15, 3, 'ku', 'good', 12.00, 3, '2026-06-26 10:33:06', 'http://localhost:5000/uploads/image_1782831538659.webp'),
(16, 3, 'rertre', 'dfds', 3.00, 23, '2026-06-26 10:33:45', 'http://localhost:5000/uploads/image_1782641880406.png'),
(17, 2, 'fsdf', 'sadsa', 213.00, 12, '2026-06-26 10:34:09', 'http://localhost:5000/uploads/image_1782649843234.jpg'),
(18, 4, 'safsaf', 'sdas', 11.00, 1, '2026-06-26 10:42:41', 'http://localhost:5000/uploads/image_1782788700013.webp');

-- --------------------------------------------------------

--
-- Table structure for table `product_categories`
--

CREATE TABLE `product_categories` (
  `category_id` int(11) NOT NULL,
  `category_name` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `product_categories`
--

INSERT INTO `product_categories` (`category_id`, `category_name`) VALUES
(1, 'Food'),
(2, 'Medicine'),
(3, 'Accessories'),
(4, 'Toys');

-- --------------------------------------------------------

--
-- Table structure for table `symptom_checks`
--

CREATE TABLE `symptom_checks` (
  `check_id` int(11) NOT NULL,
  `pet_id` int(11) DEFAULT NULL,
  `symptoms` text DEFAULT NULL,
  `ai_result` text DEFAULT NULL,
  `urgency_level` enum('low','medium','high') DEFAULT NULL,
  `created_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `system_logs`
--

CREATE TABLE `system_logs` (
  `log_id` int(11) NOT NULL,
  `admin_id` int(11) DEFAULT NULL,
  `action` text DEFAULT NULL,
  `log_time` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('client','doctor','admin') NOT NULL,
  `phone` varchar(20) DEFAULT NULL,
  `status` enum('active','inactive') DEFAULT 'active',
  `created_at` datetime NOT NULL,
  `reset_otp` varchar(10) DEFAULT NULL,
  `otp_expiry` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `full_name`, `email`, `password_hash`, `role`, `phone`, `status`, `created_at`, `reset_otp`, `otp_expiry`) VALUES
(4, 'Faran Baig', 'faranbaig007@gmail.com', '$2b$10$DI/jZKoiUtlWvAhQXqsBau3cLmcIV3UqBukpxGSD4wl8GID7g48Ju', 'admin', '03095013000', 'active', '2026-01-10 14:26:09', NULL, NULL),
(10, 'hassan imtiaz', 'hassan@gmail.com', '$2b$10$cDRMAh56ih22aW7tPrz0COJLiTWJoewHRW1yRu0KRGfDpqXCv9dXu', 'client', '03456789657', 'active', '2026-05-18 10:37:10', NULL, NULL),
(35, 'nashmia imtiaz', 'nashmiajarral@gmail.com', '$2b$10$orcQ/LmFbOXypSJWH3kmp.tBgA3iR3ow/fl1o3HemDw8sjAGe86q2', 'admin', '03260444559', 'active', '2026-05-23 16:26:36', NULL, NULL),
(52, 'sumaira imtiaz', 'sumaira@gmail.com', '$2b$10$WPS9mpimZGZlR90bB8qsCOnjMGmAk7Rn97HrSyFdDoWTL.y3.huSy', 'doctor', '03456543272', 'active', '2026-05-23 16:44:55', NULL, NULL),
(53, 'tumazir imtiaz', 'tumazir@gmail.com', '$2b$10$nWpeqCZyIHiakX7sC5tWHuwvvWnYPgO1VdgC3e3w5FWrpD0zZIp36', 'client', '03425678765', 'active', '2026-05-23 17:05:20', NULL, NULL),
(54, 'Ali Zaka', 'ali@gmail.com', '$2b$10$EBFR0dXfeJno2YzJD8TLSeRwBKUDeZENrr2XSecyVSjWxAbjQk/Hu', 'client', '03095013000', 'active', '2026-05-28 17:59:48', NULL, NULL),
(55, 'mahd', 'mahdbaig70@gmail.com', '$2b$10$zcVWO88xZP6grGUOR24rPu84liviiiiCBMCsaqPn/pFW8.wsyMw/S', 'client', '03453453770', 'active', '2026-06-07 07:58:01', NULL, NULL),
(56, 'Furqan', 'furqanabdullah@gmail.com', '$2b$10$I9UzgNSD76gps/6y15kkV.Jh6UEZIZYoMgZxCl9u5wUsv/DZP.i96', 'doctor', '03166150623', 'active', '2026-06-14 18:57:57', NULL, NULL),
(57, 'Ali', 'rana@gmail.com', '$2b$10$5lRXECXYWx/Rog6D0P.QRuaSPYEgb7CaNl2eL9pfzRXwyg85KN3Se', 'doctor', '03453453770', 'active', '2026-06-15 08:57:29', NULL, NULL),
(58, 'furqan', 'furqan@gmail.com', '$2b$10$bLpZVgYtzWOvBmOvzsUo/.ZZ25IZX3nRltQGCLPdA8GkVRJvYJcMC', 'client', '03166150623', 'active', '2026-06-16 20:45:43', NULL, NULL),
(59, 'Test User 46011', 'testuser_46011@gmail.com', '$2b$10$JfYJYXW4Iuustm0hn7meZewiasSlePzz9oVMFsoonl3jS6cd5f3AC', 'client', '03001234567', 'active', '2026-06-16 21:34:06', NULL, NULL),
(60, 'irfan', 'irfan@gmail.com', '$2b$10$Sa4TeINpfyfoMNafY8UgBebcli6ZzAKv7N6P7vWo7.j0T3C6pcxr.', 'doctor', '022363648384', 'inactive', '2026-06-16 22:10:10', NULL, NULL),
(61, 'murtaza', 'mutaza@gmail.com', '$2b$10$xEbcfBh3SeBbGGiDmdKLuei6PmshUHpdDCaxdRHUAkQsDPHxtVbmm', 'doctor', '03123458779', 'active', '2026-06-16 22:45:47', NULL, NULL),
(62, 'king', 'king@gmail.com', '$2b$10$hUZC.jmiK.dgtQcEUr6J/e0LRXfIo6/ym08IF6/11GGD9m2by/7DS', 'client', '03453453770', 'active', '2026-06-17 07:14:16', NULL, NULL),
(63, 'client1', 'client@gmail.com', '$2b$10$gk1Bv1AoNt3cUzgKogh4dOQwvUvVylcp8ZnD/o3WPccykcZTx994K', 'client', '03123455678', 'active', '2026-06-17 07:15:55', NULL, NULL),
(64, 'ko', 'ko@gmail.com', '$2b$10$blBk2n4TrkCoFJOhvdWGa.mVRV2VbFaRsQFpiAC4008tyMdIiWH5u', 'client', '02145398775', 'active', '2026-07-01 09:47:21', NULL, NULL),
(65, 'mahd', 'herobaig81@gmail.com', '$2b$10$UDvmAL/E263wx71/K761Nu2OQloLPlxYN4jlbYZS5NaryAFeHdJdy', 'doctor', '03453453770', 'active', '2026-07-09 18:09:47', NULL, NULL);

--
-- Indexes for dumped tables
--

--
-- Indexes for table `appointments`
--
ALTER TABLE `appointments`
  ADD PRIMARY KEY (`appointment_id`),
  ADD KEY `pet_id` (`pet_id`),
  ADD KEY `client_id` (`client_id`),
  ADD KEY `doctor_id` (`doctor_id`);

--
-- Indexes for table `cart`
--
ALTER TABLE `cart`
  ADD PRIMARY KEY (`cart_id`),
  ADD KEY `user_id` (`user_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `chatbot_logs`
--
ALTER TABLE `chatbot_logs`
  ADD PRIMARY KEY (`chat_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `chat_messages`
--
ALTER TABLE `chat_messages`
  ADD PRIMARY KEY (`id`),
  ADD KEY `appointment_id` (`appointment_id`),
  ADD KEY `sender_id` (`sender_id`);

--
-- Indexes for table `doctors`
--
ALTER TABLE `doctors`
  ADD PRIMARY KEY (`doctor_id`),
  ADD UNIQUE KEY `license_number` (`license_number`),
  ADD UNIQUE KEY `license_number_2` (`license_number`),
  ADD UNIQUE KEY `license_number_3` (`license_number`),
  ADD UNIQUE KEY `license_number_4` (`license_number`),
  ADD UNIQUE KEY `license_number_5` (`license_number`),
  ADD UNIQUE KEY `license_number_6` (`license_number`),
  ADD UNIQUE KEY `license_number_7` (`license_number`),
  ADD UNIQUE KEY `license_number_8` (`license_number`),
  ADD UNIQUE KEY `license_number_9` (`license_number`),
  ADD UNIQUE KEY `license_number_10` (`license_number`),
  ADD UNIQUE KEY `license_number_11` (`license_number`),
  ADD UNIQUE KEY `license_number_12` (`license_number`),
  ADD UNIQUE KEY `license_number_13` (`license_number`),
  ADD UNIQUE KEY `license_number_14` (`license_number`),
  ADD UNIQUE KEY `license_number_15` (`license_number`),
  ADD UNIQUE KEY `license_number_16` (`license_number`),
  ADD UNIQUE KEY `license_number_17` (`license_number`),
  ADD UNIQUE KEY `license_number_18` (`license_number`),
  ADD UNIQUE KEY `license_number_19` (`license_number`),
  ADD UNIQUE KEY `license_number_20` (`license_number`),
  ADD UNIQUE KEY `license_number_21` (`license_number`),
  ADD UNIQUE KEY `license_number_22` (`license_number`),
  ADD UNIQUE KEY `license_number_23` (`license_number`),
  ADD UNIQUE KEY `license_number_24` (`license_number`),
  ADD UNIQUE KEY `license_number_25` (`license_number`),
  ADD UNIQUE KEY `license_number_26` (`license_number`),
  ADD UNIQUE KEY `license_number_27` (`license_number`),
  ADD UNIQUE KEY `license_number_28` (`license_number`),
  ADD UNIQUE KEY `license_number_29` (`license_number`),
  ADD UNIQUE KEY `license_number_30` (`license_number`),
  ADD UNIQUE KEY `license_number_31` (`license_number`),
  ADD UNIQUE KEY `license_number_32` (`license_number`),
  ADD UNIQUE KEY `license_number_33` (`license_number`),
  ADD UNIQUE KEY `license_number_34` (`license_number`),
  ADD UNIQUE KEY `license_number_35` (`license_number`),
  ADD UNIQUE KEY `license_number_36` (`license_number`),
  ADD UNIQUE KEY `license_number_37` (`license_number`),
  ADD UNIQUE KEY `license_number_38` (`license_number`),
  ADD UNIQUE KEY `license_number_39` (`license_number`),
  ADD UNIQUE KEY `license_number_40` (`license_number`),
  ADD UNIQUE KEY `license_number_41` (`license_number`),
  ADD UNIQUE KEY `license_number_42` (`license_number`),
  ADD UNIQUE KEY `license_number_43` (`license_number`),
  ADD UNIQUE KEY `license_number_44` (`license_number`),
  ADD UNIQUE KEY `license_number_45` (`license_number`),
  ADD UNIQUE KEY `license_number_46` (`license_number`),
  ADD UNIQUE KEY `license_number_47` (`license_number`),
  ADD UNIQUE KEY `license_number_48` (`license_number`),
  ADD UNIQUE KEY `license_number_49` (`license_number`);

--
-- Indexes for table `doctor_requests`
--
ALTER TABLE `doctor_requests`
  ADD PRIMARY KEY (`id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `orders`
--
ALTER TABLE `orders`
  ADD PRIMARY KEY (`order_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `order_items`
--
ALTER TABLE `order_items`
  ADD PRIMARY KEY (`order_item_id`),
  ADD KEY `order_id` (`order_id`),
  ADD KEY `product_id` (`product_id`);

--
-- Indexes for table `pets`
--
ALTER TABLE `pets`
  ADD PRIMARY KEY (`pet_id`),
  ADD KEY `owner_id` (`owner_id`);

--
-- Indexes for table `pet_medical_records`
--
ALTER TABLE `pet_medical_records`
  ADD PRIMARY KEY (`record_id`),
  ADD KEY `pet_id` (`pet_id`);

--
-- Indexes for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD PRIMARY KEY (`prescription_id`),
  ADD KEY `appointment_id` (`appointment_id`),
  ADD KEY `doctor_id` (`doctor_id`);

--
-- Indexes for table `products`
--
ALTER TABLE `products`
  ADD PRIMARY KEY (`product_id`),
  ADD KEY `category_id` (`category_id`);

--
-- Indexes for table `product_categories`
--
ALTER TABLE `product_categories`
  ADD PRIMARY KEY (`category_id`);

--
-- Indexes for table `symptom_checks`
--
ALTER TABLE `symptom_checks`
  ADD PRIMARY KEY (`check_id`),
  ADD KEY `pet_id` (`pet_id`);

--
-- Indexes for table `system_logs`
--
ALTER TABLE `system_logs`
  ADD PRIMARY KEY (`log_id`),
  ADD KEY `admin_id` (`admin_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `email` (`email`),
  ADD UNIQUE KEY `email_2` (`email`),
  ADD UNIQUE KEY `email_3` (`email`),
  ADD UNIQUE KEY `email_4` (`email`),
  ADD UNIQUE KEY `email_5` (`email`),
  ADD UNIQUE KEY `email_6` (`email`),
  ADD UNIQUE KEY `email_7` (`email`),
  ADD UNIQUE KEY `email_8` (`email`),
  ADD UNIQUE KEY `email_9` (`email`),
  ADD UNIQUE KEY `email_10` (`email`),
  ADD UNIQUE KEY `email_11` (`email`),
  ADD UNIQUE KEY `email_12` (`email`),
  ADD UNIQUE KEY `email_13` (`email`),
  ADD UNIQUE KEY `email_14` (`email`),
  ADD UNIQUE KEY `email_15` (`email`),
  ADD UNIQUE KEY `email_16` (`email`),
  ADD UNIQUE KEY `email_17` (`email`),
  ADD UNIQUE KEY `email_18` (`email`),
  ADD UNIQUE KEY `email_19` (`email`),
  ADD UNIQUE KEY `email_20` (`email`),
  ADD UNIQUE KEY `email_21` (`email`),
  ADD UNIQUE KEY `email_22` (`email`),
  ADD UNIQUE KEY `email_23` (`email`),
  ADD UNIQUE KEY `email_24` (`email`),
  ADD UNIQUE KEY `email_25` (`email`),
  ADD UNIQUE KEY `email_26` (`email`),
  ADD UNIQUE KEY `email_27` (`email`),
  ADD UNIQUE KEY `email_28` (`email`),
  ADD UNIQUE KEY `email_29` (`email`),
  ADD UNIQUE KEY `email_30` (`email`),
  ADD UNIQUE KEY `email_31` (`email`),
  ADD UNIQUE KEY `email_32` (`email`),
  ADD UNIQUE KEY `email_33` (`email`),
  ADD UNIQUE KEY `email_34` (`email`),
  ADD UNIQUE KEY `email_35` (`email`),
  ADD UNIQUE KEY `email_36` (`email`),
  ADD UNIQUE KEY `email_37` (`email`),
  ADD UNIQUE KEY `email_38` (`email`),
  ADD UNIQUE KEY `email_39` (`email`),
  ADD UNIQUE KEY `email_40` (`email`),
  ADD UNIQUE KEY `email_41` (`email`),
  ADD UNIQUE KEY `email_42` (`email`),
  ADD UNIQUE KEY `email_43` (`email`),
  ADD UNIQUE KEY `email_44` (`email`),
  ADD UNIQUE KEY `email_45` (`email`),
  ADD UNIQUE KEY `email_46` (`email`),
  ADD UNIQUE KEY `email_47` (`email`),
  ADD UNIQUE KEY `email_48` (`email`),
  ADD UNIQUE KEY `email_49` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `appointments`
--
ALTER TABLE `appointments`
  MODIFY `appointment_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=63;

--
-- AUTO_INCREMENT for table `cart`
--
ALTER TABLE `cart`
  MODIFY `cart_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=52;

--
-- AUTO_INCREMENT for table `chatbot_logs`
--
ALTER TABLE `chatbot_logs`
  MODIFY `chat_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `chat_messages`
--
ALTER TABLE `chat_messages`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT for table `doctor_requests`
--
ALTER TABLE `doctor_requests`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=31;

--
-- AUTO_INCREMENT for table `orders`
--
ALTER TABLE `orders`
  MODIFY `order_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `order_items`
--
ALTER TABLE `order_items`
  MODIFY `order_item_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=29;

--
-- AUTO_INCREMENT for table `pets`
--
ALTER TABLE `pets`
  MODIFY `pet_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=23;

--
-- AUTO_INCREMENT for table `pet_medical_records`
--
ALTER TABLE `pet_medical_records`
  MODIFY `record_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `prescriptions`
--
ALTER TABLE `prescriptions`
  MODIFY `prescription_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `products`
--
ALTER TABLE `products`
  MODIFY `product_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=19;

--
-- AUTO_INCREMENT for table `product_categories`
--
ALTER TABLE `product_categories`
  MODIFY `category_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `symptom_checks`
--
ALTER TABLE `symptom_checks`
  MODIFY `check_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `system_logs`
--
ALTER TABLE `system_logs`
  MODIFY `log_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=66;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `appointments`
--
ALTER TABLE `appointments`
  ADD CONSTRAINT `appointments_ibfk_145` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`pet_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `appointments_ibfk_146` FOREIGN KEY (`client_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `appointments_ibfk_147` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `cart`
--
ALTER TABLE `cart`
  ADD CONSTRAINT `cart_ibfk_91` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `cart_ibfk_92` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `chatbot_logs`
--
ALTER TABLE `chatbot_logs`
  ADD CONSTRAINT `chatbot_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `chat_messages`
--
ALTER TABLE `chat_messages`
  ADD CONSTRAINT `chat_messages_ibfk_89` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`appointment_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `chat_messages_ibfk_90` FOREIGN KEY (`sender_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `doctors`
--
ALTER TABLE `doctors`
  ADD CONSTRAINT `doctors_ibfk_1` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE;

--
-- Constraints for table `doctor_requests`
--
ALTER TABLE `doctor_requests`
  ADD CONSTRAINT `doctor_requests_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `orders`
--
ALTER TABLE `orders`
  ADD CONSTRAINT `orders_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `order_items`
--
ALTER TABLE `order_items`
  ADD CONSTRAINT `order_items_ibfk_91` FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `order_items_ibfk_92` FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `pets`
--
ALTER TABLE `pets`
  ADD CONSTRAINT `pets_ibfk_1` FOREIGN KEY (`owner_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `pet_medical_records`
--
ALTER TABLE `pet_medical_records`
  ADD CONSTRAINT `pet_medical_records_ibfk_1` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`pet_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD CONSTRAINT `prescriptions_ibfk_94` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`appointment_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `prescriptions_ibfk_95` FOREIGN KEY (`doctor_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `products`
--
ALTER TABLE `products`
  ADD CONSTRAINT `products_ibfk_1` FOREIGN KEY (`category_id`) REFERENCES `product_categories` (`category_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `symptom_checks`
--
ALTER TABLE `symptom_checks`
  ADD CONSTRAINT `symptom_checks_ibfk_1` FOREIGN KEY (`pet_id`) REFERENCES `pets` (`pet_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `system_logs`
--
ALTER TABLE `system_logs`
  ADD CONSTRAINT `system_logs_ibfk_1` FOREIGN KEY (`admin_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
