-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 17, 2026 at 01:44 PM
-- Server version: 10.6.20-MariaDB-cll-lve-log
-- PHP Version: 8.1.34

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `wozawebco_devwizardDB`
--

-- --------------------------------------------------------

--
-- Table structure for table `address`
--

CREATE TABLE IF NOT EXISTS `address` (
  `smme_id` int(11) NOT NULL,
  `street_address_1` varchar(255) DEFAULT NULL,
  `street_address_2` varchar(255) DEFAULT NULL,
  `city` varchar(255) DEFAULT NULL,
  `province` varchar(255) DEFAULT NULL,
  `code` int(10) DEFAULT NULL,
  `country` varchar(255) DEFAULT NULL,
  `address_note` varchar(255) DEFAULT NULL,
  `location_type` varchar(15) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bank`
--

CREATE TABLE IF NOT EXISTS `bank` (
  `id` int(11) NOT NULL,
  `bank_name` varchar(50) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bdsp`
--

CREATE TABLE IF NOT EXISTS `bdsp` (
  `id` int(11) NOT NULL,
  `bdsp_name` varchar(100) DEFAULT NULL,
  `physical_address` varchar(100) DEFAULT NULL,
  `postal_address` varchar(100) DEFAULT NULL,
  `tell_number` varchar(15) DEFAULT NULL,
  `cell_number` varchar(15) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `description` longtext DEFAULT NULL,
  `registration` varchar(50) DEFAULT NULL,
  `tax_number` varchar(50) DEFAULT NULL,
  `bbbee_level` varchar(1) DEFAULT NULL,
  `products` longtext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bdsp_appointment`
--

CREATE TABLE IF NOT EXISTS `bdsp_appointment` (
  `id` int(11) NOT NULL,
  `bdsp_id` int(11) NOT NULL,
  `programme_id` int(11) NOT NULL,
  `appointment_date` date NOT NULL,
  `contract_start_date` date NOT NULL,
  `contract_end_date` date NOT NULL,
  `description` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `bdsp_emp`
--

CREATE TABLE IF NOT EXISTS `bdsp_emp` (
  `id` int(11) NOT NULL,
  `company` int(11) DEFAULT NULL,
  `name` varchar(50) DEFAULT NULL,
  `surname` varchar(50) DEFAULT NULL,
  `position` varchar(50) DEFAULT NULL,
  `role` varchar(50) DEFAULT NULL,
  `cell_number` varchar(50) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `client`
--

CREATE TABLE IF NOT EXISTS `client` (
  `id` int(5) UNSIGNED NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100) NOT NULL,
  `retainer_fee` int(100) NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `company_compliance`
--

CREATE TABLE IF NOT EXISTS `company_compliance` (
  `id` int(11) NOT NULL,
  `type_id` int(11) DEFAULT NULL,
  `registration_num` varchar(20) DEFAULT NULL,
  `smme_id` int(11) DEFAULT NULL,
  `issued_date` date DEFAULT NULL,
  `expiry_date` date DEFAULT NULL,
  `status` int(11) DEFAULT NULL,
  `isVerified` varchar(5) DEFAULT NULL,
  `verified_person` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `compliance_status`
--

CREATE TABLE IF NOT EXISTS `compliance_status` (
  `id` int(11) NOT NULL,
  `status_name` varchar(50) DEFAULT NULL,
  `date_created` date NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `compliance_type`
--

CREATE TABLE IF NOT EXISTS `compliance_type` (
  `id` int(11) NOT NULL,
  `type_name` varchar(50) DEFAULT NULL,
  `date_created` date NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `course`
--

CREATE TABLE IF NOT EXISTS `course` (
  `id` int(11) NOT NULL,
  `training_institute_id` int(11) NOT NULL,
  `course_name` varchar(255) NOT NULL,
  `course_code` varchar(50) NOT NULL,
  `duration` varchar(50) NOT NULL,
  `credits` varchar(50) NOT NULL,
  `nqf_level` varchar(50) NOT NULL,
  `description` longtext NOT NULL,
  `exam` varchar(255) NOT NULL,
  `target_audiance` varchar(255) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `documents`
--

CREATE TABLE IF NOT EXISTS `documents` (
  `id` int(11) NOT NULL,
  `category` varchar(100) NOT NULL,
  `category_id` int(11) NOT NULL,
  `document_name` varchar(100) NOT NULL,
  `document_type` varchar(100) NOT NULL,
  `document_content` longtext NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `generic_company`
--

CREATE TABLE IF NOT EXISTS `generic_company` (
  `id` int(11) NOT NULL,
  `company_name` varchar(100) NOT NULL,
  `physical_address` varchar(255) NOT NULL,
  `postal_address` varchar(255) DEFAULT NULL,
  `dept_name` varchar(255) NOT NULL,
  `dept_address` varchar(255) NOT NULL,
  `contact_name` varchar(50) NOT NULL,
  `contact_surname` varchar(50) NOT NULL,
  `contact_cell` varchar(15) NOT NULL,
  `contact_alt_cell` varchar(15) DEFAULT NULL,
  `contact_email` varchar(50) NOT NULL,
  `updated_at` datetime DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `migrations`
--

CREATE TABLE IF NOT EXISTS `migrations` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `version` varchar(255) NOT NULL,
  `class` varchar(255) NOT NULL,
  `group` varchar(255) NOT NULL,
  `namespace` varchar(255) NOT NULL,
  `time` int(11) NOT NULL,
  `batch` int(11) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `programme`
--

CREATE TABLE IF NOT EXISTS `programme` (
  `id` int(11) NOT NULL,
  `programme_name` varchar(100) NOT NULL,
  `description` varchar(255) NOT NULL,
  `programme_type` int(11) NOT NULL,
  `generic_company_id` int(11) NOT NULL,
  `start_date` date NOT NULL,
  `end_date` date NOT NULL,
  `budget` decimal(14,2) NOT NULL,
  `sponsor_name` varchar(50) DEFAULT NULL,
  `sponsor_surname` varchar(50) DEFAULT NULL,
  `sponsor_cell` varchar(15) DEFAULT NULL,
  `sponsor_alt_cell` varchar(15) DEFAULT NULL,
  `sponsor_email` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `programme_course`
--

CREATE TABLE IF NOT EXISTS `programme_course` (
  `id` int(11) NOT NULL,
  `programme_id` int(11) NOT NULL,
  `course_id` int(11) NOT NULL,
  `status` int(11) NOT NULL,
  `budget` decimal(13,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `programme_course_status`
--

CREATE TABLE IF NOT EXISTS `programme_course_status` (
  `ID` int(11) NOT NULL,
  `status_name` varchar(50) NOT NULL,
  `date_created` date NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `programme_documents`
--

CREATE TABLE IF NOT EXISTS `programme_documents` (
  `id` int(11) NOT NULL,
  `programme_id` int(11) NOT NULL,
  `category` varchar(50) NOT NULL,
  `document_name` varchar(255) NOT NULL,
  `document_type` varchar(100) NOT NULL,
  `document_content` longblob NOT NULL,
  `file_size` bigint(20) DEFAULT NULL,
  `uploaded_by` varchar(100) DEFAULT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `programme_type`
--

CREATE TABLE IF NOT EXISTS `programme_type` (
  `id` int(11) NOT NULL,
  `type_name` varchar(255) DEFAULT NULL,
  `description` longtext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `raw_service_providers`
--

CREATE TABLE IF NOT EXISTS `raw_service_providers` (
  `ID` int(11) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `surname` varchar(50) DEFAULT NULL,
  `company_name` varchar(50) DEFAULT NULL,
  `city` varchar(50) DEFAULT NULL,
  `province` varchar(50) DEFAULT NULL,
  `tel_no` varchar(15) DEFAULT NULL,
  `cell_no` varchar(15) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `service_type` text DEFAULT NULL,
  `comment` longtext DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `service_provider`
--

CREATE TABLE IF NOT EXISTS `service_provider` (
  `id` int(11) NOT NULL,
  `name` varchar(50) DEFAULT NULL,
  `surname` varchar(50) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL,
  `tel_number` varchar(15) DEFAULT NULL,
  `cell_number` varchar(15) DEFAULT NULL,
  `qualification` varchar(255) DEFAULT NULL,
  `specialization` varchar(255) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `service_provider_ratings`
--

CREATE TABLE IF NOT EXISTS `service_provider_ratings` (
  `id` int(11) NOT NULL,
  `service_provider_id` int(11) NOT NULL,
  `focus_area` varchar(100) NOT NULL,
  `rating` tinyint(3) UNSIGNED NOT NULL,
  `comment` text DEFAULT NULL,
  `rated_by` varchar(150) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ;

-- --------------------------------------------------------

--
-- Table structure for table `service_provider_role`
--

CREATE TABLE IF NOT EXISTS `service_provider_role` (
  `id` int(11) NOT NULL,
  `service_provider_id` int(11) NOT NULL,
  `service_type_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `service_type`
--

CREATE TABLE IF NOT EXISTS `service_type` (
  `id` int(11) NOT NULL,
  `type` varchar(100) NOT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smme`
--

CREATE TABLE IF NOT EXISTS `smme` (
  `id` int(11) NOT NULL,
  `smme_name` varchar(100) DEFAULT NULL,
  `trading_name` varchar(255) DEFAULT NULL,
  `business_type` varchar(50) DEFAULT NULL,
  `products` longtext DEFAULT NULL,
  `description` longtext DEFAULT NULL,
  `postal_address` varchar(255) DEFAULT NULL,
  `registration_number` varchar(15) DEFAULT NULL,
  `web_address` varchar(255) DEFAULT NULL,
  `tax_number` bigint(255) DEFAULT NULL,
  `vat_number` bigint(20) DEFAULT NULL,
  `vendor_number` int(20) DEFAULT NULL,
  `bbbee` int(11) DEFAULT NULL,
  `black_owned` varchar(5) DEFAULT NULL,
  `woman_owned` varchar(5) DEFAULT NULL,
  `youth_owned` varchar(5) DEFAULT NULL,
  `disabled_owned` varchar(5) DEFAULT NULL,
  `industry` varchar(50) DEFAULT NULL,
  `business_years` varchar(50) DEFAULT NULL,
  `programme` varchar(50) DEFAULT NULL,
  `contact_origin` varchar(100) DEFAULT NULL,
  `registered` varchar(50) DEFAULT NULL,
  `is_primary_bank` varchar(5) DEFAULT NULL,
  `primary_bank_name` varchar(50) DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smme_appointment`
--

CREATE TABLE IF NOT EXISTS `smme_appointment` (
  `id` int(11) NOT NULL,
  `smme_id` int(11) NOT NULL,
  `programme_id` int(11) NOT NULL,
  `appointment_date` date NOT NULL,
  `status` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smme_contacts`
--

CREATE TABLE IF NOT EXISTS `smme_contacts` (
  `id` int(11) NOT NULL,
  `smme_id` int(11) DEFAULT NULL,
  `full_names` varchar(50) DEFAULT NULL,
  `tell_number` varchar(15) DEFAULT NULL,
  `cell_number` varchar(15) DEFAULT NULL,
  `position` varchar(50) DEFAULT NULL,
  `email` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smme_emp`
--

CREATE TABLE IF NOT EXISTS `smme_emp` (
  `id` int(11) NOT NULL,
  `company` int(11) DEFAULT NULL,
  `name` varchar(50) NOT NULL,
  `surname` varchar(50) NOT NULL,
  `position` varchar(50) DEFAULT NULL,
  `role` varchar(50) DEFAULT NULL,
  `cell_number` varchar(50) NOT NULL,
  `email` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smme_employee_stats`
--

CREATE TABLE IF NOT EXISTS `smme_employee_stats` (
  `id` int(11) NOT NULL,
  `smme_id` int(11) DEFAULT NULL,
  `full_time` int(11) DEFAULT NULL,
  `part_time` int(11) DEFAULT NULL,
  `casual` int(11) DEFAULT NULL,
  `updated_date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smme_status`
--

CREATE TABLE IF NOT EXISTS `smme_status` (
  `ID` int(11) NOT NULL,
  `status_name` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `smme_turnover`
--

CREATE TABLE IF NOT EXISTS `smme_turnover` (
  `id` int(11) NOT NULL,
  `smme_id` int(11) NOT NULL,
  `turnover` decimal(13,2) DEFAULT NULL,
  `year` varchar(5) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet`
--

CREATE TABLE IF NOT EXISTS `timesheet` (
  `id` int(11) NOT NULL,
  `date` date NOT NULL,
  `project_id` int(11) NOT NULL,
  `company_id` int(11) NOT NULL,
  `general_activity` varchar(100) DEFAULT NULL,
  `activity_id` int(11) DEFAULT NULL,
  `work_type` varchar(100) DEFAULT NULL,
  `work_type_id` int(11) DEFAULT NULL,
  `duration` time NOT NULL,
  `comment` varchar(255) DEFAULT NULL,
  `user_id` int(5) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet_activity`
--

CREATE TABLE IF NOT EXISTS `timesheet_activity` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet_companies`
--

CREATE TABLE IF NOT EXISTS `timesheet_companies` (
  `id` int(11) NOT NULL,
  `company_name` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet_company_status`
--

CREATE TABLE IF NOT EXISTS `timesheet_company_status` (
  `id` int(11) NOT NULL,
  `status` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet_disbursement`
--

CREATE TABLE IF NOT EXISTS `timesheet_disbursement` (
  `id` int(11) NOT NULL,
  `user_id` int(11) NOT NULL,
  `item_name` varchar(100) DEFAULT NULL,
  `units` int(11) DEFAULT NULL,
  `price_per_unit` decimal(11,0) DEFAULT NULL,
  `date` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet_project`
--

CREATE TABLE IF NOT EXISTS `timesheet_project` (
  `id` int(11) NOT NULL,
  `project_name` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet_project_companies`
--

CREATE TABLE IF NOT EXISTS `timesheet_project_companies` (
  `id` int(11) NOT NULL,
  `project_id` int(11) NOT NULL,
  `company_id` int(11) NOT NULL,
  `status` int(11) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `timesheet_work_type`
--

CREATE TABLE IF NOT EXISTS `timesheet_work_type` (
  `id` int(11) NOT NULL,
  `name` varchar(150) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1,
  `created_at` timestamp NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `training_event`
--

CREATE TABLE IF NOT EXISTS `training_event` (
  `id` int(11) NOT NULL,
  `programme_course_id` int(11) NOT NULL,
  `status_id` int(11) NOT NULL,
  `service_provider_id` int(11) NOT NULL,
  `venue_id` int(11) NOT NULL,
  `event_date` date NOT NULL,
  `start_time` time NOT NULL,
  `end_time` time NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `training_event_attendance`
--

CREATE TABLE IF NOT EXISTS `training_event_attendance` (
  `id` int(11) NOT NULL,
  `event_id` int(11) NOT NULL,
  `smme_id` int(11) NOT NULL,
  `attendee` varchar(50) NOT NULL,
  `email` varchar(50) DEFAULT NULL,
  `tel_number` varchar(20) DEFAULT NULL,
  `age` int(2) DEFAULT NULL,
  `gender` varchar(1) DEFAULT NULL,
  `qualification` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `training_event_invitations`
--

CREATE TABLE IF NOT EXISTS `training_event_invitations` (
  `id` int(11) NOT NULL,
  `training_event_id` int(11) NOT NULL,
  `smme_id` int(11) NOT NULL,
  `invitation_status` enum('invited','confirmed','declined','attended','cancelled') DEFAULT 'confirmed',
  `invited_by` int(11) DEFAULT NULL,
  `invited_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `response_at` timestamp NULL DEFAULT NULL,
  `notes` text DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

-- --------------------------------------------------------

--
-- Table structure for table `training_event_status`
--

CREATE TABLE IF NOT EXISTS `training_event_status` (
  `ID` int(11) NOT NULL,
  `status_date` date NOT NULL DEFAULT current_timestamp(),
  `status_name` varchar(40) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `training_institude`
--

CREATE TABLE IF NOT EXISTS `training_institude` (
  `id` int(11) NOT NULL,
  `name` varchar(255) NOT NULL,
  `address` varchar(255) NOT NULL,
  `tel_number` varchar(15) NOT NULL,
  `email` varchar(50) NOT NULL,
  `seta_accreddited` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `training_venue`
--

CREATE TABLE IF NOT EXISTS `training_venue` (
  `id` int(11) NOT NULL,
  `venue_name` varchar(100) NOT NULL,
  `address` varchar(100) NOT NULL,
  `tel_number` varchar(20) NOT NULL,
  `email` varchar(50) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `user`
--

CREATE TABLE IF NOT EXISTS `user` (
  `id` int(5) NOT NULL,
  `first_name` varchar(50) NOT NULL,
  `last_name` varchar(50) DEFAULT NULL,
  `phone_number` varchar(15) DEFAULT NULL,
  `job_title` varchar(50) DEFAULT NULL,
  `department` varchar(50) DEFAULT NULL,
  `bio` text DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(50) DEFAULT NULL,
  `active` tinyint(1) NOT NULL DEFAULT 0,
  `failed_login_attempts` int(11) NOT NULL DEFAULT 0,
  `lockout_time` datetime DEFAULT NULL,
  `updated_at` datetime DEFAULT NULL,
  `created_at` datetime DEFAULT current_timestamp(),
  `last_login` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `address`
--
ALTER TABLE `address`
  ADD PRIMARY KEY IF NOT EXISTS (`smme_id`);

--
-- Indexes for table `bank`
--
ALTER TABLE `bank`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `bdsp`
--
ALTER TABLE `bdsp`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS `bdsp_name` (`bdsp_name`);

--
-- Indexes for table `bdsp_appointment`
--
ALTER TABLE `bdsp_appointment`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `bdsp_id` (`bdsp_id`),
  ADD KEY IF NOT EXISTS `programme_id` (`programme_id`);

--
-- Indexes for table `bdsp_emp`
--
ALTER TABLE `bdsp_emp`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `COMPANY_NAME` (`company`);

--
-- Indexes for table `client`
--
ALTER TABLE `client`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS `email` (`email`),
  ADD UNIQUE KEY IF NOT EXISTS `retainer_fee` (`retainer_fee`);

--
-- Indexes for table `company_compliance`
--
ALTER TABLE `company_compliance`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `compliance_status`
--
ALTER TABLE `compliance_status`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `compliance_type`
--
ALTER TABLE `compliance_type`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `course`
--
ALTER TABLE `course`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `training_Institute_ID` (`training_institute_id`);

--
-- Indexes for table `documents`
--
ALTER TABLE `documents`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `generic_company`
--
ALTER TABLE `generic_company`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `migrations`
--
ALTER TABLE `migrations`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `programme`
--
ALTER TABLE `programme`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `programme_type` (`programme_type`),
  ADD KEY IF NOT EXISTS `generic_company_id` (`generic_company_id`);

--
-- Indexes for table `programme_course`
--
ALTER TABLE `programme_course`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `programme_id` (`programme_id`),
  ADD KEY IF NOT EXISTS `course_id` (`course_id`),
  ADD KEY IF NOT EXISTS `status` (`status`);

--
-- Indexes for table `programme_course_status`
--
ALTER TABLE `programme_course_status`
  ADD PRIMARY KEY IF NOT EXISTS (`ID`);

--
-- Indexes for table `programme_documents`
--
ALTER TABLE `programme_documents`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `idx_category` (`category`),
  ADD KEY IF NOT EXISTS `idx_uploaded_at` (`uploaded_at`),
  ADD KEY IF NOT EXISTS `programme_document_fk1` (`programme_id`);

--
-- Indexes for table `programme_type`
--
ALTER TABLE `programme_type`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS`Programme Type Name` (`type_name`);

--
-- Indexes for table `raw_service_providers`
--
ALTER TABLE `raw_service_providers`
  ADD PRIMARY KEY IF NOT EXISTS (`ID`);

--
-- Indexes for table `service_provider`
--
ALTER TABLE `service_provider`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `service_provider_ratings`
--
ALTER TABLE `service_provider_ratings`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `idx_service_provider_ratings_provider` (`service_provider_id`);

--
-- Indexes for table `service_provider_role`
--
ALTER TABLE `service_provider_role`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `service_provider_id` (`service_provider_id`),
  ADD KEY IF NOT EXISTS `service_type_id` (`service_type_id`);

--
-- Indexes for table `service_type`
--
ALTER TABLE `service_type`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `smme`
--
ALTER TABLE `smme`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS`smme_name` (`smme_name`);

--
-- Indexes for table `smme_appointment`
--
ALTER TABLE `smme_appointment`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `smme_id` (`smme_id`),
  ADD KEY IF NOT EXISTS `programme_id` (`programme_id`),
  ADD KEY IF NOT EXISTS `status` (`status`);

--
-- Indexes for table `smme_contacts`
--
ALTER TABLE `smme_contacts`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `smme_contacts_fk1` (`smme_id`);

--
-- Indexes for table `smme_emp`
--
ALTER TABLE `smme_emp`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `smme_employee_stats`
--
ALTER TABLE `smme_employee_stats`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `smme_employee_stats_fk1` (`smme_id`);

--
-- Indexes for table `smme_status`
--
ALTER TABLE `smme_status`
  ADD PRIMARY KEY IF NOT EXISTS (`ID`);

--
-- Indexes for table `smme_turnover`
--
ALTER TABLE `smme_turnover`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `smme_turnover_fk1` (`smme_id`);

--
-- Indexes for table `timesheet`
--
ALTER TABLE `timesheet`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `timesheet_project_fk1` (`project_id`),
  ADD KEY IF NOT EXISTS `timesheet_project_fk2` (`company_id`),
  ADD KEY IF NOT EXISTS `idx_timesheet_activity` (`activity_id`),
  ADD KEY IF NOT EXISTS `idx_timesheet_work_type` (`work_type_id`);

--
-- Indexes for table `timesheet_activity`
--
ALTER TABLE `timesheet_activity`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS`uq_timesheet_activity_name` (`name`);

--
-- Indexes for table `timesheet_companies`
--
ALTER TABLE `timesheet_companies`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `timesheet_company_status`
--
ALTER TABLE `timesheet_company_status`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `timesheet_disbursement`
--
ALTER TABLE `timesheet_disbursement`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `timesheet_project`
--
ALTER TABLE `timesheet_project`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `timesheet_project_companies`
--
ALTER TABLE `timesheet_project_companies`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `project_id` (`project_id`),
  ADD KEY IF NOT EXISTS `timesheet_project_companies_ibfk_3` (`status`),
  ADD KEY IF NOT EXISTS `timesheet_project_companies_ibfk_2` (`company_id`);

--
-- Indexes for table `timesheet_work_type`
--
ALTER TABLE `timesheet_work_type`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS`uq_timesheet_work_type_name` (`name`);

--
-- Indexes for table `training_event`
--
ALTER TABLE `training_event`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD KEY IF NOT EXISTS `programme_course_id` (`programme_course_id`),
  ADD KEY IF NOT EXISTS `service_provider_id` (`service_provider_id`),
  ADD KEY IF NOT EXISTS `status_id` (`status_id`),
  ADD KEY IF NOT EXISTS `venue_id` (`venue_id`);

--
-- Indexes for table `training_event_attendance`
--
ALTER TABLE `training_event_attendance`
  ADD PRIMARY KEY IF NOT EXISTS (`id`) USING BTREE,
  ADD KEY IF NOT EXISTS `smme_id` (`smme_id`),
  ADD KEY IF NOT EXISTS `training_event_attendance_ibfk_2` (`event_id`);

--
-- Indexes for table `training_event_invitations`
--
ALTER TABLE `training_event_invitations`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS`unique_invitation` (`training_event_id`,`smme_id`),
  ADD KEY IF NOT EXISTS `smme_id` (`smme_id`);

--
-- Indexes for table `training_event_status`
--
ALTER TABLE `training_event_status`
  ADD PRIMARY KEY IF NOT EXISTS (`ID`);

--
-- Indexes for table `training_institude`
--
ALTER TABLE `training_institude`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `training_venue`
--
ALTER TABLE `training_venue`
  ADD PRIMARY KEY IF NOT EXISTS (`id`);

--
-- Indexes for table `user`
--
ALTER TABLE `user`
  ADD PRIMARY KEY IF NOT EXISTS (`id`),
  ADD UNIQUE KEY IF NOT EXISTS`email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `bank`
--
ALTER TABLE `bank`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bdsp`
--
ALTER TABLE `bdsp`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bdsp_appointment`
--
ALTER TABLE `bdsp_appointment`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `bdsp_emp`
--
ALTER TABLE `bdsp_emp`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `client`
--
ALTER TABLE `client`
  MODIFY `id` int(5) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `company_compliance`
--
ALTER TABLE `company_compliance`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `compliance_status`
--
ALTER TABLE `compliance_status`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `compliance_type`
--
ALTER TABLE `compliance_type`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `course`
--
ALTER TABLE `course`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `documents`
--
ALTER TABLE `documents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `generic_company`
--
ALTER TABLE `generic_company`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `migrations`
--
ALTER TABLE `migrations`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `programme`
--
ALTER TABLE `programme`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `programme_course`
--
ALTER TABLE `programme_course`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `programme_course_status`
--
ALTER TABLE `programme_course_status`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `programme_documents`
--
ALTER TABLE `programme_documents`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `programme_type`
--
ALTER TABLE `programme_type`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `raw_service_providers`
--
ALTER TABLE `raw_service_providers`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `service_provider`
--
ALTER TABLE `service_provider`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `service_provider_ratings`
--
ALTER TABLE `service_provider_ratings`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `service_provider_role`
--
ALTER TABLE `service_provider_role`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `service_type`
--
ALTER TABLE `service_type`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `smme`
--
ALTER TABLE `smme`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `smme_appointment`
--
ALTER TABLE `smme_appointment`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `smme_contacts`
--
ALTER TABLE `smme_contacts`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `smme_emp`
--
ALTER TABLE `smme_emp`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `smme_employee_stats`
--
ALTER TABLE `smme_employee_stats`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `smme_status`
--
ALTER TABLE `smme_status`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `smme_turnover`
--
ALTER TABLE `smme_turnover`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet`
--
ALTER TABLE `timesheet`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet_activity`
--
ALTER TABLE `timesheet_activity`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet_companies`
--
ALTER TABLE `timesheet_companies`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet_company_status`
--
ALTER TABLE `timesheet_company_status`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet_disbursement`
--
ALTER TABLE `timesheet_disbursement`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet_project`
--
ALTER TABLE `timesheet_project`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet_project_companies`
--
ALTER TABLE `timesheet_project_companies`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `timesheet_work_type`
--
ALTER TABLE `timesheet_work_type`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `training_event`
--
ALTER TABLE `training_event`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `training_event_attendance`
--
ALTER TABLE `training_event_attendance`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `training_event_invitations`
--
ALTER TABLE `training_event_invitations`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `training_event_status`
--
ALTER TABLE `training_event_status`
  MODIFY `ID` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `training_institude`
--
ALTER TABLE `training_institude`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `training_venue`
--
ALTER TABLE `training_venue`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `user`
--
ALTER TABLE `user`
  MODIFY `id` int(5) NOT NULL AUTO_INCREMENT;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `address`
--
ALTER TABLE `address`
  ADD CONSTRAINT `address_ibfk_1` FOREIGN KEY IF NOT EXISTS  (`smme_id`) REFERENCES `smme` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `bdsp_appointment`
--
ALTER TABLE `bdsp_appointment`
  ADD CONSTRAINT `bdsp_appointment_ibfk_1` FOREIGN KEY IF NOT EXISTS (`bdsp_id`) REFERENCES `bdsp` (`id`),
  ADD CONSTRAINT `bdsp_appointment_ibfk_2` FOREIGN KEY IF NOT EXISTS (`programme_id`) REFERENCES `programme` (`id`);

--
-- Constraints for table `bdsp_emp`
--
ALTER TABLE `bdsp_emp`
  ADD CONSTRAINT `bdsp_emp_ibfk_1` FOREIGN KEY IF NOT EXISTS (`company`) REFERENCES `bdsp` (`id`);

--
-- Constraints for table `programme`
--
ALTER TABLE `programme`
  ADD CONSTRAINT `programme_ibfk_1` FOREIGN KEY IF NOT EXISTS (`programme_type`) REFERENCES `programme_type` (`id`),
  ADD CONSTRAINT `programme_ibfk_2` FOREIGN KEY IF NOT EXISTS (`generic_company_id`) REFERENCES `generic_company` (`id`);

--
-- Constraints for table `programme_course`
--
ALTER TABLE `programme_course`
  ADD CONSTRAINT `programme_course_ibfk_1` FOREIGN KEY IF NOT EXISTS (`programme_id`) REFERENCES `programme` (`id`),
  ADD CONSTRAINT `programme_course_ibfk_2` FOREIGN KEY IF NOT EXISTS (`course_id`) REFERENCES `course` (`id`),
  ADD CONSTRAINT `programme_course_ibfk_3` FOREIGN KEY IF NOT EXISTS (`status`) REFERENCES `programme_course_status` (`ID`);

--
-- Constraints for table `programme_documents`
--
ALTER TABLE `programme_documents`
  ADD CONSTRAINT `programme_document_fk1` FOREIGN KEY IF NOT EXISTS (`programme_id`) REFERENCES `programme` (`id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `service_provider_ratings`
--
ALTER TABLE `service_provider_ratings`
  ADD CONSTRAINT `fk_service_provider_ratings_provider` FOREIGN KEY IF NOT EXISTS (`service_provider_id`) REFERENCES `raw_service_providers` (`ID`) ON DELETE CASCADE;

--
-- Constraints for table `service_provider_role`
--
ALTER TABLE `service_provider_role`
  ADD CONSTRAINT `service_provider_role_ibfk_1` FOREIGN KEY IF NOT EXISTS (`service_provider_id`) REFERENCES `service_provider` (`id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `service_provider_role_ibfk_2` FOREIGN KEY IF NOT EXISTS (`service_type_id`) REFERENCES `service_type` (`id`);

--
-- Constraints for table `smme_appointment`
--
ALTER TABLE `smme_appointment`
  ADD CONSTRAINT `smme_appointment_ibfk_1` FOREIGN KEY IF NOT EXISTS (`smme_id`) REFERENCES `smme` (`id`),
  ADD CONSTRAINT `smme_appointment_ibfk_2` FOREIGN KEY IF NOT EXISTS (`programme_id`) REFERENCES `programme` (`id`),
  ADD CONSTRAINT `smme_appointment_ibfk_3` FOREIGN KEY IF NOT EXISTS (`status`) REFERENCES `smme_status` (`ID`);

--
-- Constraints for table `smme_contacts`
--
ALTER TABLE `smme_contacts`
  ADD CONSTRAINT `smme_contacts_fk1` FOREIGN KEY IF NOT EXISTS (`smme_id`) REFERENCES `smme` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `smme_employee_stats`
--
ALTER TABLE `smme_employee_stats`
  ADD CONSTRAINT `smme_employee_stats_fk1` FOREIGN KEY IF NOT EXISTS (`smme_id`) REFERENCES `smme` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `smme_turnover`
--
ALTER TABLE `smme_turnover`
  ADD CONSTRAINT `smme_turnover_fk1` FOREIGN KEY IF NOT EXISTS (`smme_id`) REFERENCES `smme` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `timesheet`
--
ALTER TABLE `timesheet`
  ADD CONSTRAINT `fk_timesheet_activity` FOREIGN KEY IF NOT EXISTS (`activity_id`) REFERENCES `timesheet_activity` (`id`),
  ADD CONSTRAINT `fk_timesheet_work_type` FOREIGN KEY IF NOT EXISTS (`work_type_id`) REFERENCES `timesheet_work_type` (`id`),
  ADD CONSTRAINT `timesheet_project_fk1` FOREIGN KEY IF NOT EXISTS (`project_id`) REFERENCES `timesheet_project` (`id`);

--
-- Constraints for table `training_event`
--
ALTER TABLE `training_event`
  ADD CONSTRAINT `training_event_ibfk_1` FOREIGN KEY IF NOT EXISTS (`programme_course_id`) REFERENCES `programme_course` (`id`),
  ADD CONSTRAINT `training_event_ibfk_2` FOREIGN KEY IF NOT EXISTS (`service_provider_id`) REFERENCES `service_provider` (`id`),
  ADD CONSTRAINT `training_event_ibfk_3` FOREIGN KEY IF NOT EXISTS (`status_id`) REFERENCES `training_event_status` (`ID`),
  ADD CONSTRAINT `training_event_ibfk_4` FOREIGN KEY IF NOT EXISTS (`venue_id`) REFERENCES `training_venue` (`id`);

--
-- Constraints for table `training_event_attendance`
--
ALTER TABLE `training_event_attendance`
  ADD CONSTRAINT `training_event_attendance_ibfk_1` FOREIGN KEY IF NOT EXISTS (`smme_id`) REFERENCES `smme` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `training_event_attendance_ibfk_2` FOREIGN KEY IF NOT EXISTS (`event_id`) REFERENCES `training_event` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `training_event_invitations`
--
ALTER TABLE `training_event_invitations`
  ADD CONSTRAINT `training_event_invitations_ibfk_1` FOREIGN KEY IF NOT EXISTS (`training_event_id`) REFERENCES `training_event` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `training_event_invitations_ibfk_2` FOREIGN KEY IF NOT EXISTS (`smme_id`) REFERENCES `smme` (`id`) ON DELETE CASCADE;

-- --------------------------------------------------------

--
-- Table structure for table `assessment`
--

CREATE TABLE IF NOT EXISTS `assessment` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `smme` int(11) NOT NULL,
  `programme` int(11) NOT NULL,
  `assessment_date` datetime NOT NULL,
  `status` enum ('Postponed', 'Completed', 'Scheduled', 'Cancelled', 'Requested'),
  `scheduled_by` varchar(50),
  `creation_date` datetime DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_smme_assessment FOREIGN KEY (smme) REFERENCES smme(id),
  CONSTRAINT fk_programme_assessment FOREIGN KEY (programme) REFERENCES programme(id) 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `related_assessment`
--
-- THIS IS HOW I'VE IMPLEMENTED IT NOW BECAUSE I ASSUME AN ASSESSMENT CAN BE RELATED TO MULTIPLE ASSESSMENTS
CREATE TABLE IF NOT EXISTS `related_assessments` (
  `assessment_id` int(11) NOT NULL,
  `related_assessment` int(11) NOT NULL,

  PRIMARY KEY (`assessment_id`, `related_assessment`),
  CONSTRAINT fk_assessment_relation FOREIGN KEY (`assessment_id`) REFERENCES assessment(id),
  CONSTRAINT fk_related_assessment FOREIGN KEY (`related_assessment`) REFERENCES assessment(id),

  CHECK (`assessment_id` != `related_assessment`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assessment_bdsp_participant`
--
CREATE TABLE IF NOT EXISTS `assessment_bdsp_participant` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `bdsp_emp` int(11) NOT NULL,
  `assessment_id` int(11) NOT NULL,

  CONSTRAINT fk_bdsp_participant FOREIGN KEY (bdsp_emp) REFERENCES bdsp_emp(id),
  CONSTRAINT fk_assess_bdsp FOREIGN KEY (assessment_id) REFERENCES assessment(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assessment_smme_participant`
--
CREATE TABLE IF NOT EXISTS `assessment_smme_participant` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `smme_emp` int(11) NOT NULL,
  `assessment_id` int(11) NOT NULL,

  CONSTRAINT fk_smme_participant FOREIGN KEY (smme_emp) REFERENCES smme_emp(id),
  CONSTRAINT fk_assess_smme FOREIGN KEY (assessment_id) REFERENCES assessment(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assessment_generic_participant`
--
CREATE TABLE IF NOT EXISTS `assessment_generic_participant` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `assessment_id` int(11) NOT NULL,
  `full_name` varchar(50) NOT NULL,
  `role` varchar(50) NOT NULL,

  CONSTRAINT fk_assess_generic FOREIGN KEY (assessment_id) REFERENCES assessment(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `assessment_type`
--
CREATE TABLE IF NOT EXISTS `assessment_type` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `event_type` varchar(50) NOT NULL,
  `type_description` varchar(300) NOT NULL,
  `created` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `assessment_type`
--
CREATE TABLE IF NOT EXISTS `assessment_category` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `category` varchar(50) NOT NULL,
  `parent_id` int(11) DEFAULT NULL,
  `created` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `business_assessment`
--
CREATE TABLE IF NOT EXISTS `business_assessment` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `smme` int(11) NOT NULL,
  `assessment_event` int(11) NOT NULL,
  `assessment_type` int(11) NOT NULL,
  `category` int(11) NOT NULL,
  `description` longtext DEFAULT NULL,

  CONSTRAINT fk_business_assessment_smme FOREIGN KEY (smme) REFERENCES smme(id),
  CONSTRAINT fk_business_assessment_event FOREIGN KEY (assessment_event) REFERENCES assessment(id),
  CONSTRAINT fk_business_assessment_type FOREIGN KEY (assessment_type) REFERENCES assessment_type(id),
  CONSTRAINT fk_business_assessment_category FOREIGN KEY (category) REFERENCES assessment_category(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `assessment_outcome`
--
CREATE TABLE IF NOT EXISTS `assessment_outcome` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `smme` int(11) NOT NULL,
  `assessment_event` int(11) NOT NULL,
  `status` enum ('Approved', 'Declined', 'Resubmit'),
  `submission_date` datetime DEFAULT CURRENT_TIMESTAMP,
  `report` mediumblob DEFAULT NULL,
  `reviewer` varchar(50) DEFAULT NULL,
  `review_date` datetime DEFAULT NULL,
  `approved_by` varchar(50) DEFAULT NULL,
  `approved_date` datetime DEFAULT NULL,

  CONSTRAINT fk_outcome_smme FOREIGN KEY (smme) REFERENCES smme(id),
  CONSTRAINT fk_outcome_assessment FOREIGN KEY (assessment_event) REFERENCES assessment(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `assessment_gap`
--
CREATE TABLE IF NOT EXISTS `assessment_gap` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `outcome` int(11) NOT NULL,
  `gap_name` varchar(50) NOT NULL,
  `category` enum ('HR', 'Finances', 'Strategy', 'Operations', 'Marketing', 'Sales', 'IT', 'Back Office'),
  `description` longtext DEFAULT NULL,

  CONSTRAINT fk_outcome_gap FOREIGN KEY (outcome) REFERENCES assessment_outcome(id)xc
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `assessment_gap`
--
CREATE TABLE IF NOT EXISTS `assessment_gap_solution` (
  `id` int(11) NOT NULL PRIMARY KEY,
  `outcome` int(11) NOT NULL,
  `assessment_gap` int(11) NOT NULL,
  `solution` longtext NOT NULL,
  `solution_deadline` datetime NOT NULL, -- I'M NOT SURE IF solution_date means the date it was proposed or the goal date for it to be implemented
  `solution_category` enum ('Training', 'Mentorship', 'Executive', 'Coaching', 'Financial Support', 'Equipment Support', 'Marketing'),
  `status` enum ('Approved', 'Declined', 'Implemented', 'Submitted', 'Under Implemented', 'Signed off by BDSP', 'Signed off by SMME'),
  `status_comment` longtext DEFAULT NULL,
  `budget` decimal(14,2) NOT NULL,
  `cost` decimal(14,2) DEFAULT NULL,
  `evidence` varchar(200) DEFAULT NULL,
  `course` int(11) DEFAULT NULL,

  CONSTRAINT fk_outcome_solution FOREIGN KEY (outcome) REFERENCES assessment_outcome(id),
  CONSTRAINT fk_gap_solution FOREIGN KEY (assessment_gap) REFERENCES assessment_gap(id),
  CONSTRAINT fk_solution_course FOREIGN KEY (course) REFERENCES course(id) 
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
