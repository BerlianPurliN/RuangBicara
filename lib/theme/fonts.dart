import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppFonts {
  // Heading / Judul Besar (Contoh: "Halo, Berlian")
  static TextStyle headingLarge({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    color: color,
  );

  // Heading / Judul Section (Contoh: "Bagaimana perasaanmu hari ini?")
  static TextStyle headingMedium({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 18,
    fontWeight: FontWeight.w700,
    color: color,
  );

  // Judul Card / Sub-judul (Contoh: nama konselor)
  static TextStyle title({Color? color}) => GoogleFonts.plusJakartaSans(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: color,
  );

  // Teks Body standar
  static TextStyle body({
    Color? color,
    FontWeight fontWeight = FontWeight.w400,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: 13,
    fontWeight: fontWeight,
    color: color,
  );

  // Teks kecil / Caption / Label Bottom Navbar
  static TextStyle caption({
    Color? color,
    FontWeight fontWeight = FontWeight.w500,
  }) => GoogleFonts.plusJakartaSans(
    fontSize: 11,
    fontWeight: fontWeight,
    color: color,
  );
}
