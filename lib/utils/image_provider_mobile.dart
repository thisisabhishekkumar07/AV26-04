import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

ImageProvider getImageProvider(XFile file) => FileImage(File(file.path));
