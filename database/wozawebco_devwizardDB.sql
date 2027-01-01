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
-- Table structure for table `assessment_event`
--

CREATE TABLE IF NOT EXISTS `assessment_event` (
  `id` int(11) NOT NULL PRIMARY KEY AUTO_INCREMENT,
  `smme` int(11) NOT NULL,
  `programme` int(11) NOT NULL,
  `assessment_date` datetime NOT NULL,
  `status` enum ('Postponed', 'Completed', 'Scheduled', 'Cancelled', 'Requested'),
  `status_comment` LONGTEXT,
  `scheduled_by` varchar(50),
  `scheduled_date` datetime,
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
  `assessment_id` int(11) NOT NULL ,
  `related_assessment` int(11) NOT NULL,

  PRIMARY KEY (`assessment_id`, `related_assessment`),
  CONSTRAINT fk_assessment_relation FOREIGN KEY (`assessment_id`) REFERENCES assessment_event(id),
  CONSTRAINT fk_related_assessment FOREIGN KEY (`related_assessment`) REFERENCES assessment_event(id),

  CHECK (`assessment_id` != `related_assessment`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assessment_bdsp_participant`
--
CREATE TABLE IF NOT EXISTS `assessment_bdsp_participant` (
  `id` int(11) NOT NULL PRIMARY KEY AUTO_INCREMENT,
  `bdsp_emp` int(11) NOT NULL,
  `assessment_id` int(11) NOT NULL,

  CONSTRAINT fk_bdsp_participant FOREIGN KEY (bdsp_emp) REFERENCES bdsp_emp(id),
  CONSTRAINT fk_assess_bdsp FOREIGN KEY (assessment_id) REFERENCES assessment_event(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assessment_smme_participant`
--
CREATE TABLE IF NOT EXISTS `assessment_smme_participant` (
  `id` int(11) NOT NULL PRIMARY KEY AUTO_INCREMENT,
  `smme_emp` int(11) NOT NULL,
  `assessment_id` int(11) NOT NULL,

  CONSTRAINT fk_smme_participant FOREIGN KEY (smme_emp) REFERENCES smme_emp(id),
  CONSTRAINT fk_assess_smme FOREIGN KEY (assessment_id) REFERENCES assessment_event(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `assessment_generic_participant`
--
CREATE TABLE IF NOT EXISTS `assessment_generic_participant` (
  `id` int(11) NOT NULL PRIMARY KEY AUTO_INCREMENT,
  `assessment_id` int(11) NOT NULL,
  `full_name` varchar(50) NOT NULL,
  `role` varchar(50) NOT NULL,

  CONSTRAINT fk_assess_generic FOREIGN KEY (assessment_id) REFERENCES assessment_event(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `assessment_type`
--
CREATE TABLE IF NOT EXISTS `assessment_type` (
  `id` int(11) NOT NULL PRIMARY KEY AUTO_INCREMENT,
  `event_type` varchar(50) NOT NULL,
  `type_description` varchar(300) NOT NULL,
  `created` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------

--
-- Table structure for table `assessment_type`
--
CREATE TABLE IF NOT EXISTS `assessment_category` (
  `id` int(11) NOT NULL PRIMARY KEY AUTO_INCREMENT,
  `category` varchar(50) NOT NULL,
  `parent_id` int(11) DEFAULT NULL,
  `created` datetime DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb3 COLLATE=utf8mb3_general_ci;
-- --------------------------------------------------------
--
-- Table structure for table `assessment_outcome`
--
CREATE TABLE IF NOT EXISTS `assessment_outcome` (
  `id` int(11) NOT NULL PRIMARY KEY ,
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
  CONSTRAINT fk_outcome_assessment FOREIGN KEY (assessment_event) REFERENCES assessment_event(id)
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

  CONSTRAINT fk_outcome_gap FOREIGN KEY (outcome) REFERENCES assessment_outcome(id)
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



CREATE TABLE IF NOT EXISTS `assessment_template` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `name` varchar(100) NOT NULL,
  `version` varchar(10) NOT NULL,
  `is_active` tinyint(1) NOT NULL DEFAULT 1 COMMENT 'Offer this version for new questionnaires',
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_template_version` (`name`, `version`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `assessment_section` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `template_id` int(11) NOT NULL,
  `section_no` int(11) NOT NULL,
  `section_key` VARCHAR(50) NOT NULL
  `title` varchar(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_section_no` (`template_id`, `section_no`),
  CONSTRAINT `fk_q_section_template` FOREIGN KEY (`template_id`) REFERENCES `assessment_template` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

CREATE TABLE IF NOT EXISTS `assessment_question` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `section_id` int(11) NOT NULL,
  `code` varchar(50) NOT NULL COMMENT 'Stable name to use in code, e.g. business_vision',
  `prompt` varchar(500) NOT NULL,
  `sort_order` int(11) NOT NULL,
  `is_required` tinyint(1) NOT NULL DEFAULT 0 COMMENT 'Must be answered before Submit; never blocks a draft',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_question_code` (`section_id`, `code`),
  CONSTRAINT `fk_q_question_section` FOREIGN KEY (`section_id`) REFERENCES `assessment_section` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- B. One filled-in questionnaire per assessment
--    Assessment date, SMME and sponsor come from assessment -> programme.
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `assessment_form` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `event_id` int(11) NOT NULL,
  `template_id` int(11) NOT NULL,
  `status` enum('Draft','Submitted') NOT NULL DEFAULT 'Draft',
  `prepared_for` varchar(255) DEFAULT NULL COMMENT 'Company director/s names on the cover',
  `consultant_id` int(11) DEFAULT NULL COMMENT 'bdsp_emp: gives the cover name, email and cell',
  `created_by` int(11) DEFAULT NULL,
  `updated_by` int(11) DEFAULT NULL,
  `submitted_by` int(11) DEFAULT NULL,
  `type` int(11) DEFAULT NULL,
  `category` int(11) DEFAULT NULL,
  `created_at` datetime NOT NULL DEFAULT current_timestamp(),
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  `submitted_at` datetime DEFAULT NULL COMMENT 'Most recent submission',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_form_assessment` (`assessment_id`),
  KEY `idx_form_status` (`status`),
  CONSTRAINT `fk_form_event` FOREIGN KEY (`event_id`) REFERENCES `assessment_event` (`id`),
  CONSTRAINT `fk_form_template` FOREIGN KEY (`template_id`) REFERENCES `assessment_template` (`id`),
  CONSTRAINT `fk_form_consultant` FOREIGN KEY (`consultant_id`) REFERENCES `bdsp_emp` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_form_created_by` FOREIGN KEY (`created_by`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_form_updated_by` FOREIGN KEY (`updated_by`) REFERENCES `user` (`id`) ON DELETE SET NULL,
  CONSTRAINT `fk_form_submitted_by` FOREIGN KEY (`submitted_by`) REFERENCES `user` (`id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- One row per form section 
CREATE TABLE IF NOT EXISTS `assessment_form_section` (
  `form_id`     INT(11) NOT NULL,
  `section_id`  INT(11) NOT NULL,
  `is_complete` TINYINT(1) NOT NULL DEFAULT 0,
  `assessor_rating` ENUM('1','2','3','4','5') DEFAULT NULL,
  `support` TINYINT(1) DEFAULT NULL,
  version     INT(11) NOT NULL DEFAULT 1,
  PRIMARY KEY (form_id, section_id),
  FOREIGN KEY (form_id) REFERENCES assessment_form (id) ON DELETE CASCADE,
  FOREIGN KEY (section_id) REFERENCES assessment_section (id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- One row per answered question (all the written questions).
CREATE TABLE IF NOT EXISTS `assessment_answer` (
  `form_id` int(11) NOT NULL,
  `question_id` int(11) NOT NULL,
  `answer` longtext DEFAULT NULL,
  `updated_at` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`form_id`, `question_id`),
  CONSTRAINT `fk_q_answer_form` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE,
  CONSTRAINT `fk_q_answer_question` FOREIGN KEY (`question_id`) REFERENCES `assessment_question` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- C. Section 1: business details as they were at assessment time.
--    Pre-fill from smme, then edit here. The smme record is not touched.
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `assessment_business_details` (
  `form_id` int(11) NOT NULL,
  `business_name` varchar(100) DEFAULT NULL,
  `business_sector` varchar(100) DEFAULT NULL,
  `trading_name` varchar(255) DEFAULT NULL,
  `registration_number` varchar(20) DEFAULT NULL,
  `vat_number` varchar(20) DEFAULT NULL,
  `business_owners` varchar(500) DEFAULT NULL,
  `landline` varchar(20) DEFAULT NULL,
  `mobile` varchar(20) DEFAULT NULL,
  `email` varchar(100) DEFAULT NULL,
  `physical_address` text DEFAULT NULL,
  `web_address` varchar(255) DEFAULT NULL,
  `core_business` text DEFAULT NULL,
  `number_of_employees` int(11) DEFAULT NULL,
  `start_of_operations` varchar(50) DEFAULT NULL,
  `accreditation` varchar(255) DEFAULT NULL COMMENT 'ISO / industry accreditation',
  `bbbee_status` varchar(20) DEFAULT NULL,
  `black_ownership` varchar(20) DEFAULT NULL COMMENT 'Yes/No or a percentage',
  `black_women_ownership` varchar(20) DEFAULT NULL COMMENT 'Yes/No or a percentage',
  `youth_ownership` varchar(20) DEFAULT NULL COMMENT 'Yes/No or a percentage',
  `enterprise_size` enum('EME','QSE','Generic') DEFAULT NULL,
  PRIMARY KEY (`form_id`),
  CONSTRAINT `fk_q_details_form` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- D. The tables on the form where the user can add rows.
--    row_no is the position on screen.
-- ------------------------------------------------------------

-- Section 2
CREATE TABLE IF NOT EXISTS `assessment_shareholder` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `row_no` int(11) NOT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `id_number` varchar(255) DEFAULT NULL COMMENT 'Encrypt in the app; sized to fit the encrypted value',
  `race` varchar(20) DEFAULT NULL,
  `gender` enum('F','M') DEFAULT NULL,
  `is_youth` tinyint(1) DEFAULT NULL,
  `is_plwd` tinyint(1) DEFAULT NULL COMMENT 'Person living with a disability',
  `ownership_pct` decimal(5,2) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_shareholder_row` (`form_id`, `row_no`),
  CONSTRAINT `fk_q_shareholder` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_q_shareholder_pct` CHECK (`ownership_pct` BETWEEN 0 AND 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 3: goal and its key challenge, under three headings
CREATE TABLE IF NOT EXISTS `assessment_strategic_goal` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `goal_area` enum('Winning Customers Preferences','Creating Sustainable Competitive Advantage','Financial Performance') NOT NULL,
  `row_no` int(11) NOT NULL,
  `goal` text DEFAULT NULL,
  `key_challenge` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_goal_row` (`form_id`, `goal_area`, `row_no`),
  CONSTRAINT `fk_q_goal` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 3: strategy milestones, grouped by time period
CREATE TABLE IF NOT EXISTS `assessment_milestone` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `period` enum('Near Term','Medium Term','Long Term') NOT NULL COMMENT 'Near = 0-2 years, Medium = 2-5 years, Long = 5+ years',
  `row_no` int(11) NOT NULL,
  `milestone` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_milestone_row` (`form_id`, `period`, `row_no`),
  CONSTRAINT `fk_q_milestone` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 3
CREATE TABLE IF NOT EXISTS `assessment_milestone_barrier` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `row_no` int(11) NOT NULL,
  `barrier` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_barrier_row` (`form_id`, `row_no`),
  CONSTRAINT `fk_q_barrier` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 4
CREATE TABLE IF NOT EXISTS `assessment_value_driver` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `row_no` int(11) NOT NULL,
  `value_driver` varchar(255) DEFAULT NULL,
  `comment` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_driver_row` (`form_id`, `row_no`),
  CONSTRAINT `fk_q_driver` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 5
CREATE TABLE IF NOT EXISTS `assessment_product` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `row_no` int(11) NOT NULL,
  `product_service` varchar(255) DEFAULT NULL,
  `sales_pct` decimal(5,2) DEFAULT NULL COMMENT '% of total sales',
  `key_customers` text DEFAULT NULL,
  `key_competitors` text DEFAULT NULL,
  `sales_trend` enum('Increasing','Decreasing','Static') DEFAULT NULL,
  `trend_reason` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_product_row` (`form_id`, `row_no`),
  CONSTRAINT `fk_q_product` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE,
  CONSTRAINT `chk_q_product_pct` CHECK (`sales_pct` BETWEEN 0 AND 100)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 8
CREATE TABLE IF NOT EXISTS `assessment_equipment` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `row_no` int(11) NOT NULL,
  `equipment` varchar(255) DEFAULT NULL,
  `has_equipment` tinyint(1) DEFAULT NULL COMMENT '1 = yes, 0 = no, NULL = not answered yet',
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_equipment_row` (`form_id`, `row_no`),
  CONSTRAINT `fk_q_equipment` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 10
CREATE TABLE IF NOT EXISTS `assessment_senior_member` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `row_no` int(11) NOT NULL,
  `full_name` varchar(100) DEFAULT NULL,
  `qualifications` text DEFAULT NULL,
  `experience` text DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_senior_row` (`form_id`, `row_no`),
  CONSTRAINT `fk_q_senior` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- Section 11: one row per year. GP and NP figures are calculated by the
-- database, so never insert or update those four columns.
CREATE TABLE IF NOT EXISTS `assessment_financial_year` (
  `id` int(11) NOT NULL AUTO_INCREMENT,
  `form_id` int(11) NOT NULL,
  `financial_year` smallint(6) NOT NULL,
  `turnover` decimal(14,2) DEFAULT NULL,
  `cost_of_sales` decimal(14,2) DEFAULT NULL,
  `expenses` decimal(14,2) DEFAULT NULL,
  `gross_profit` decimal(16,2) GENERATED ALWAYS AS (`turnover` - `cost_of_sales`) VIRTUAL,
  `gross_profit_pct` decimal(20,2) GENERATED ALWAYS AS ((`turnover` - `cost_of_sales`) / NULLIF(`turnover`, 0) * 100) VIRTUAL,
  `net_profit` decimal(16,2) GENERATED ALWAYS AS (`turnover` - `cost_of_sales` - `expenses`) VIRTUAL,
  `net_profit_pct` decimal(20,2) GENERATED ALWAYS AS ((`turnover` - `cost_of_sales` - `expenses`) / NULLIF(`turnover`, 0) * 100) VIRTUAL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_q_financial_year` (`form_id`, `financial_year`),
  CONSTRAINT `fk_q_financial` FOREIGN KEY (`form_id`) REFERENCES `assessment_form` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- ------------------------------------------------------------
-- E. Seed the v3 form
-- ------------------------------------------------------------

INSERT INTO `assessment_template` (`name`, `version`) VALUES ('Business Assessment', 'v3')
ON DUPLICATE KEY UPDATE `name` = VALUES(`name`);

SET @template_id = (SELECT `id` FROM `assessment_template` WHERE `name` = 'Business Assessment' AND `version` = 'v3');

INSERT INTO `assessment_section` (`template_id`, `section_no`, `title`) VALUES
(@template_id, 1,  'Business Details'),
(@template_id, 2,  'Company Ownership and Partnerships'),
(@template_id, 3,  'Understanding the Business''s History and Vision'),
(@template_id, 4,  'Understanding the Industry'),
(@template_id, 5,  'Understanding the Business''s Products / Services'),
(@template_id, 6,  'Understanding Relationship to Customers'),
(@template_id, 7,  'Understanding the Business Sales & Marketing'),
(@template_id, 8,  'Understanding the Business Premises, Equipment and Assets'),
(@template_id, 9,  'Understanding Company Operations'),
(@template_id, 10, 'Understanding the Business Owner and Human Resources'),
(@template_id, 11, 'Understanding the Business''s Finances'),
(@template_id, 12, 'Understanding the Business Relationship with the Company Sponsoring the Programme'),
(@template_id, 13, 'Understanding the Legal and Environmental Landscape'),
(@template_id, 14, 'Business Risk'),
(@template_id, 15, 'Business SWOT Analysis & Future Growth'),
(@template_id, 16, 'Further Support'),
(@template_id, 17, 'Conclusion')
ON DUPLICATE KEY UPDATE `title` = VALUES(`title`);

INSERT INTO `assessment_question` (`section_id`, `sort_order`, `code`, `prompt`)
SELECT s.`id`, q.`sort_order`, q.`code`, q.`prompt`
FROM (
  SELECT 2 AS `section_no`, 1 AS `sort_order`, 'company_owners' AS `code`, 'Who owns the company?' AS `prompt`
  UNION ALL SELECT 2, 2, 'advisory_board', 'Do you have a team of advisors, e.g. a board, whether formal or informal?'
  UNION ALL SELECT 2, 3, 'partnerships', 'Is the business part of any partnerships/joint ventures?'

  UNION ALL SELECT 3, 1, 'business_start', 'How did the business start?'
  UNION ALL SELECT 3, 2, 'business_vision', 'What is your vision for the business?'

  UNION ALL SELECT 4, 1, 'industry_rivalry', 'Rivalry among current players (How is the competition?)'
  UNION ALL SELECT 4, 2, 'industry_new_entrants', 'Threat of new entrants (How difficult is it to enter this industry?)'
  UNION ALL SELECT 4, 3, 'industry_buyer_power', 'Bargaining power of buyers (Do buyers determine the price of your services, or do you determine the price?)'
  UNION ALL SELECT 4, 4, 'industry_supplier_power', 'Bargaining power of suppliers (In terms of companies supplying services/products to you, who determines the price, you or them?)'
  UNION ALL SELECT 4, 5, 'industry_substitutes', 'Threat of substitute products or services (Can your customers replace your products/services with something else, and how easy would this be?)'

  UNION ALL SELECT 5, 1, 'value_delivered', 'What value do you deliver to customers?'
  UNION ALL SELECT 5, 2, 'problems_solved', 'Which one of your customers'' problems are you solving?'
  UNION ALL SELECT 5, 3, 'future_products', 'Future products and services'

  UNION ALL SELECT 6, 1, 'satisfaction_measure', 'How do you measure customer satisfaction?'
  UNION ALL SELECT 6, 2, 'customer_relationship', 'How is your relationship with customers now?'

  UNION ALL SELECT 7, 1, 'closing_leads', 'How do you conclude transactions with potential leads?'
  UNION ALL SELECT 7, 2, 'customer_growth', 'How do you grow your customer base?'
  UNION ALL SELECT 7, 3, 'business_development_spend', 'How much time/money do you dedicate to business development?'
  UNION ALL SELECT 7, 4, 'customer_awareness', 'How do potential customers know about you?'
  UNION ALL SELECT 7, 5, 'marketing_plan', 'What constitutes your marketing plan?'

  UNION ALL SELECT 8, 1, 'operating_location', 'Where is the business operating from?'
  UNION ALL SELECT 8, 2, 'premises_type', 'Is it an office, warehouse or at home?'
  UNION ALL SELECT 8, 3, 'premises_tenure', 'Are the premises rented or owned? If rented, how long is the lease?'
  UNION ALL SELECT 8, 4, 'equipment_needed', 'Which equipment and assets are required to operate this business successfully?'
  UNION ALL SELECT 8, 5, 'equipment_complete', 'Does the company have all the equipment?'

  UNION ALL SELECT 9, 1, 'business_processes', 'What are the high-level business processes that the business executes?'
  UNION ALL SELECT 9, 2, 'processes_documented', 'Are the processes documented?'
  UNION ALL SELECT 9, 3, 'quality_management', 'Is there a quality management system?'

  UNION ALL SELECT 10, 1, 'org_structure', 'Organisational structure (ask for the org structure)'
  UNION ALL SELECT 10, 2, 'job_descriptions', 'Job descriptions (Are these documented?)'
  UNION ALL SELECT 10, 3, 'staff_cost_benefit', 'Staff cost/benefit (Are you aware of staff cost versus value?) Is the company understaffed or overstaffed?'
  UNION ALL SELECT 10, 4, 'employee_training', 'Employee training: what is the plan for employee training?'
  UNION ALL SELECT 10, 5, 'employee_profile', 'Employee profile (What are the typical qualifications, experience and age of staff members?)'

  UNION ALL SELECT 11, 1, 'financial_performance', 'How is the business doing? Are you breaking even, making a profit, making a loss?'

  UNION ALL SELECT 12, 1, 'sponsor_supplier', 'Is the business doing any work for the sponsoring company (as a supplier)?'
  UNION ALL SELECT 12, 2, 'service_users', 'Who are the users of the service you provide? / Who do you report to when you deliver the service?'
  UNION ALL SELECT 12, 3, 'main_bank', 'Which bank is your main bank?'
  UNION ALL SELECT 12, 4, 'credit_facilities', 'Which credit facilities do you have?'

  UNION ALL SELECT 13, 1, 'regulatory_compliance', 'Regulatory compliance (Is the company compliant with CIPC, SARS, COIDA, OHS, industry requirements, POPIA etc.? Ask for documents)'
  UNION ALL SELECT 13, 2, 'industry_regulations', 'Industry regulations'
  UNION ALL SELECT 13, 3, 'legal_documents', 'Legal documents (Does the business have the legal documents it needs: employee contracts, service level agreements etc.?)'
  UNION ALL SELECT 13, 4, 'ip_protection', 'Is IP protection required?'
  UNION ALL SELECT 13, 5, 'legal_challenges', 'Are there any legal challenges at the moment?'

  UNION ALL SELECT 14, 1, 'business_risks', 'Are there any risks that the business is concerned about?'

  UNION ALL SELECT 15, 1, 'swot_strengths', 'Strengths'
  UNION ALL SELECT 15, 2, 'swot_weaknesses', 'Weaknesses'
  UNION ALL SELECT 15, 3, 'swot_opportunities', 'Opportunities'
  UNION ALL SELECT 15, 4, 'swot_threats', 'Threats'

  UNION ALL SELECT 16, 1, 'credit_support', 'Does the business need support to apply for credit (overdraft, vehicle etc.)?'
  UNION ALL SELECT 16, 2, 'growth_phase', 'Is the business going through a growth phase that we need to pay attention to?'

  UNION ALL SELECT 17, 1, 'conclusion', 'Conclusion'
) q
JOIN `assessment_section` s ON s.`template_id` = @template_id AND s.`section_no` = q.`section_no`
ON DUPLICATE KEY UPDATE `prompt` = VALUES(`prompt`), `sort_order` = VALUES(`sort_order`);


-- FK checks are off only because MariaDB refuses to modify a referenced id.
-- NO_AUTO_VALUE_ON_ZERO keeps any existing row with id 0 as it is.
SET @old_fk = @@FOREIGN_KEY_CHECKS, @old_mode = @@SQL_MODE;
SET FOREIGN_KEY_CHECKS = 0, SQL_MODE = CONCAT(@@SQL_MODE, ',NO_AUTO_VALUE_ON_ZERO');

ALTER TABLE `assessment_event` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_bdsp_participant` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_smme_participant` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_generic_participant` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_type` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_category` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `business_assessment` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_outcome` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_gap` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;
ALTER TABLE `assessment_gap_solution` MODIFY `id` int(11) NOT NULL AUTO_INCREMENT;

SET FOREIGN_KEY_CHECKS = @old_fk, SQL_MODE = @old_mode;

COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
