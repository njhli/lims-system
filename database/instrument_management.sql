-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 11, 2026 at 08:04 AM
-- Server version: 10.11.16-MariaDB
-- PHP Version: 8.5.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `instrument_management`
--

-- --------------------------------------------------------

--
-- Table structure for table `analytical_instrument`
--

CREATE TABLE `analytical_instrument` (
  `id` int(11) NOT NULL,
  `acronym` varchar(50) NOT NULL,
  `instrument_name` varchar(255) NOT NULL,
  `model` varchar(255) DEFAULT NULL,
  `manufacturer` varchar(255) DEFAULT NULL,
  `svc_contract` varchar(50) DEFAULT NULL,
  `pm_date` date DEFAULT NULL,
  `rate` decimal(10,2) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `analytical_instrument`
--

INSERT INTO `analytical_instrument` (`id`, `acronym`, `instrument_name`, `model`, `manufacturer`, `svc_contract`, `pm_date`, `rate`, `created_at`) VALUES
(4, 'AAS', 'Atomic Absorption Spectroscopy', 'AAnalyst™ 400', 'Perkin Elmer', '', NULL, 25.00, '2026-10-19 07:34:58'),
(5, 'ASAP', 'Surface Area and Porosimetry System', 'ASAP2020', 'Micromeritics', '', NULL, 30.00, '2026-10-19 07:37:19'),
(6, 'FESEM', 'Field-Emission Scanning Electron Microscope', 'Quanta400F', 'FEI', '', NULL, 50.00, '2026-10-19 07:39:14'),
(7, 'TGA1', 'Thermogravimetric Analyzer / Differential Scanning Calorimetry', 'TGA-DSC1', 'Metler Toledo', '', NULL, 30.00, '2026-10-29 08:55:35'),
(8, 'TGA2', 'Thermogravimetric Analyzer / Differential Scanning Calorimetry', 'STA6000', 'Perkin Elmer', '', NULL, 30.00, '2026-10-30 06:47:50'),
(9, 'UV-Vis', 'UV-Vis Spectrometer', 'Lamda 35', 'Perkin Elmer', '', '0000-00-00', 20.00, '2026-11-04 03:03:22'),
(11, 'XRD', 'Powder X-ray Diffraction System', 'X\'pert Powder Pro', 'PANalytical', '', NULL, 30.00, '2026-11-11 03:26:15'),
(12, 'Zetasizer', 'Nano-Particle Analyzer', 'Nano zs', 'Malvern', '', NULL, 20.00, '2026-11-11 03:26:56'),
(13, 'GCMS', 'Gas chromatography–mass spectrometry', 'Clarus 680', 'Perkin Elmer', '', NULL, 30.00, '2026-11-11 03:27:32'),
(14, 'HPLC', 'High Performance Liquid Chromatography', 'Infinity 2600', 'Agilent', '', NULL, 20.00, '2026-11-11 03:28:04'),
(15, 'DMA', 'Dynamic Mechanical Analyzer', 'DMA8000', 'Perkin Elmer', '', NULL, 20.00, '2026-11-11 03:29:05'),
(16, 'DSC', 'Differential Scanning Calorimeter', 'Q2000', 'TA Instrument', '', NULL, 35.00, '2026-11-11 03:29:46');

-- --------------------------------------------------------

--
-- Table structure for table `department`
--

CREATE TABLE `department` (
  `id` int(11) NOT NULL,
  `department` varchar(100) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `department`
--

INSERT INTO `department` (`id`, `department`) VALUES
(1, 'Chemical Engineering'),
(2, 'Mechanical Engineering'),
(3, 'Electrical & Electronics Eng.'),
(4, 'Civil Engineering'),
(5, 'Foundation Engineering'),
(6, 'Pharmacy'),
(7, 'Biomedical Sciences'),
(8, 'Bioscience'),
(9, 'Analytical Unit'),
(10, 'Applied Mathematics'),
(11, 'Foundation Science'),
(12, 'Env & Geographical Science'),
(13, 'External'),
(14, 'Faculty of Science and Engineering - Technical');

-- --------------------------------------------------------

--
-- Table structure for table `instrument_usage`
--

CREATE TABLE `instrument_usage` (
  `id` int(11) NOT NULL,
  `student_id` int(11) NOT NULL,
  `instrument_id` int(11) NOT NULL,
  `usage_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL,
  `charges` decimal(10,2) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `duration` decimal(5,2) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `instrument_usage`
--

INSERT INTO `instrument_usage` (`id`, `student_id`, `instrument_id`, `usage_date`, `start_time`, `end_time`, `charges`, `created_at`, `duration`) VALUES
(5, 12, 8, '2026-11-02', '11:20:00', '15:20:00', 120.00, '2026-11-02 03:24:51', 4.00),
(7, 14, 6, '2026-11-04', '14:57:00', '19:57:00', 250.00, '2026-11-03 23:57:36', 5.00),
(8, 15, 9, '2026-11-04', '15:10:00', '22:10:00', 140.00, '2026-11-04 07:10:51', NULL),
(9, 18, 8, '2026-11-05', '15:13:00', '21:13:00', 180.00, '2026-11-04 07:13:55', NULL),
(10, 18, 4, '2026-11-06', '15:50:00', '21:50:00', 150.00, '2026-11-04 07:50:15', NULL),
(11, 18, 6, '2026-11-05', '14:57:00', '18:57:00', 200.00, '2026-11-05 06:57:17', NULL),
(12, 18, 5, '2026-11-05', '14:57:00', '18:57:00', 120.00, '2026-11-05 06:57:56', NULL),
(13, 12, 7, '2026-11-05', '10:58:00', '14:58:00', 120.00, '2026-11-05 06:58:43', NULL),
(14, 25, 9, '2026-11-05', '09:04:00', '15:04:00', 120.00, '2026-11-05 07:04:17', NULL),
(15, 24, 6, '2026-11-10', '15:04:00', '20:04:00', 250.00, '2026-11-05 07:04:48', NULL),
(16, 23, 7, '2026-11-08', '09:05:00', '15:05:00', 180.00, '2026-11-05 07:05:30', NULL),
(17, 26, 5, '2026-12-16', '10:46:00', '17:46:00', 210.00, '2026-11-06 02:47:02', NULL),
(18, 12, 6, '2026-11-10', '11:47:00', '17:47:00', 300.00, '2026-11-10 03:47:12', NULL),
(19, 18, 6, '2026-11-10', '11:47:00', '17:47:00', 300.00, '2026-11-10 03:47:28', NULL),
(20, 12, 7, '2026-11-16', '14:26:00', '21:26:00', 210.00, '2026-11-11 06:27:00', NULL),
(21, 12, 8, '2026-11-16', '14:26:00', '21:26:00', 210.00, '2026-11-11 06:27:01', NULL),
(22, 12, 11, '2026-11-16', '14:26:00', '21:26:00', 210.00, '2026-11-11 06:27:01', NULL),
(23, 12, 5, '2026-11-16', '14:26:00', '21:26:00', 210.00, '2026-11-11 06:27:01', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `student`
--

CREATE TABLE `student` (
  `id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `department_id` int(11) DEFAULT NULL,
  `email_address` varchar(255) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `supervisor_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `student`
--

INSERT INTO `student` (`id`, `full_name`, `department_id`, `email_address`, `created_at`, `supervisor_id`) VALUES
(12, 'najihah', 9, 'najihah@gmail.com', '2026-11-02 02:07:28', 1),
(14, 'najwa', 12, 'najwa@test.com', '2026-11-03 02:38:36', 1),
(15, 'Zarif', 5, 'zarif@test.com', '2026-11-03 03:16:25', 3),
(16, 'Farah', 8, 'farah@test.com', '2026-11-03 03:23:38', 3),
(17, 'shahadah', 7, 'shahadah@test.com', '2026-11-03 03:34:36', 4),
(18, 'marliana', 6, 'marliana@test.com', '2026-11-04 07:13:02', 2),
(19, 'sam', 10, 'sam@test.com', '2026-11-05 07:00:50', 3),
(20, 'mee', 7, 'mee@test.com', '2026-11-05 07:01:14', 4),
(21, 'rajesh', 8, 'rajesh@test.com', '2026-11-05 07:01:51', 1),
(22, 'wahidah', 1, 'wahidah@test.com', '2026-11-05 07:02:20', 4),
(23, 'said', 11, 'said@test.com', '2026-11-05 07:02:53', 3),
(24, 'kimi', 2, 'kimi@test.com', '2026-11-05 07:03:15', 2),
(25, 'sharifah', 5, 'sharifah@test.com', '2026-11-05 07:03:46', 1),
(26, 'bella', 13, 'bella@test.com', '2026-11-06 02:46:15', 2);

-- --------------------------------------------------------

--
-- Table structure for table `supervisor`
--

CREATE TABLE `supervisor` (
  `id` int(11) NOT NULL,
  `title` varchar(20) DEFAULT NULL,
  `Supervisor_Name` varchar(100) DEFAULT NULL,
  `department_id` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `supervisor`
--

INSERT INTO `supervisor` (`id`, `title`, `Supervisor_Name`, `department_id`) VALUES
(1, 'Dr', 'farahwahidah', 3),
(2, 'Prof', 'Megat', 3),
(3, 'Ms', 'Diyana', 3),
(4, 'Prof', 'kamarul', 10),
(5, 'Dr', 'Faridah', 12);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `first_name` varchar(50) DEFAULT NULL,
  `last_name` varchar(50) DEFAULT NULL,
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `username`, `password_hash`, `first_name`, `last_name`, `is_active`, `created_at`, `updated_at`) VALUES
(1, 'najihah', '$2y$12$R68PI6oPbOuT6Tdf6qmiFe5FAWmDe5fLyPfCIgPvcfWdS3.17JSP6', NULL, NULL, 1, '2026-11-11 03:08:14', '2026-11-11 03:08:14');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `analytical_instrument`
--
ALTER TABLE `analytical_instrument`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `department`
--
ALTER TABLE `department`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `instrument_usage`
--
ALTER TABLE `instrument_usage`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fk_booking_student` (`student_id`),
  ADD KEY `fk_booking_instrument` (`instrument_id`);

--
-- Indexes for table `student`
--
ALTER TABLE `student`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email_address` (`email_address`),
  ADD KEY `fk_s_dept` (`department_id`),
  ADD KEY `fk_sv_s` (`supervisor_id`);

--
-- Indexes for table `supervisor`
--
ALTER TABLE `supervisor`
  ADD PRIMARY KEY (`id`),
  ADD KEY `department_id` (`department_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `username` (`username`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `analytical_instrument`
--
ALTER TABLE `analytical_instrument`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=17;

--
-- AUTO_INCREMENT for table `department`
--
ALTER TABLE `department`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=15;

--
-- AUTO_INCREMENT for table `instrument_usage`
--
ALTER TABLE `instrument_usage`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=24;

--
-- AUTO_INCREMENT for table `student`
--
ALTER TABLE `student`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=28;

--
-- AUTO_INCREMENT for table `supervisor`
--
ALTER TABLE `supervisor`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `instrument_usage`
--
ALTER TABLE `instrument_usage`
  ADD CONSTRAINT `fk_booking_instrument` FOREIGN KEY (`instrument_id`) REFERENCES `analytical_instrument` (`id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `fk_booking_student` FOREIGN KEY (`student_id`) REFERENCES `student` (`id`) ON UPDATE CASCADE;

--
-- Constraints for table `student`
--
ALTER TABLE `student`
  ADD CONSTRAINT `fk_s_dept` FOREIGN KEY (`department_id`) REFERENCES `department` (`id`),
  ADD CONSTRAINT `fk_sv_s` FOREIGN KEY (`supervisor_id`) REFERENCES `supervisor` (`id`);

--
-- Constraints for table `supervisor`
--
ALTER TABLE `supervisor`
  ADD CONSTRAINT `supervisor_ibfk_1` FOREIGN KEY (`department_id`) REFERENCES `department` (`id`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
