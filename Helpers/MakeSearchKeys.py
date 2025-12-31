ECE_zero = ['Amphitheater 1 (Amph1)', 'Amphitheater 2 (Amph2)', 'Amphitheater 3 (Amph3)', 'Amphitheater 4 (Amph4)', 'Amphitheater 5 (Amph5)', 'Room 1', 'Room 2', 'Room 3', 'Room 4', 'Room 5', 'Room 6', 'Room 7', 'Room 8', 'Room 9', 'Room 10', 'Room 11', 'Room 12', 'Room 13']
ECE_firstA = ['Room 1 (A.1.13)', 'Room 2 (A.1.12)', 'Room 3 (A.1.11)', 'Room 4 (A.1.10)', 'Room 5 (A.1.09)', 'Room 104 (A.1.8)', 'Room 103 (A.1.7)', 'Room 102 (A.1.6)', 'Room 101 (A.1.5)']
ECE_firstB = ['Room B.1.1', 'Room B.1.2', 'Room B.1.3', 'Room B.1.4', 'Room B.1.5', 'Room B.1.6', 'Room B.1.7', 'Room B.1.8', 'Room B.1.9', 'Room B.1.10', 'Room B.1.11', 'Room B.1.12', 'Room B.1.13', 'Room B.1.14', 'Room B.1.15', 'Room B.1.16', 'Room B.1.17', 'Room B.1.19', 'Room B.1.20', 'Room B.1.21']
ECE_firstG = ['Room G1.1', 'Room G1.2', 'Room G1.3']

ECE_secondA = ['Room 6 (A.2.5)','Room7 (A.2.6)','Room 8 (A.2.7)','Room 9 (A.2.8)','Room 10 (A.2.9)']
ECE_secondB = ['Room B.2.1', 'Room B.2.2', 'Room B.2.3', 'Room B.2.4', 'Room B.2.5', 'Room B.2.6', 'Room B.2.7', 'Room B.2.8', 'Room B.2.9', 'Room B.2.10', 'Room B.2.11', 'Room B.2.12', 'Room B.2.13', 'Room B.2.14', 'Room B.2.15', 'Room B.2.16', 'Room B.2.17', 'Room B.2.18', 'Room B.2.19', 'Room B.2.20', 'Room B.2.21']
ECE_secondG = ['Room G2.1.a','Room G2.1.b','Room G2.1.c', 'Room G2.2', 'Room G2.3']

ECE_thirdB = ['Room B.3.1', 'Room B.3.2', 'Room B.3.3', 'Room B.3.4', 'Room B.3.5', 'Room B.3.6', 'Room B.3.7', 'Room B.3.8', 'Room B.3.9', 'Room B.3.10', 'Room B.3.11', 'Room B.3.12', 'Room B.3.13', 'Room B.3.14', 'Room B.3.15', 'Room B.3.16', 'Room B.3.17', 'Room B.3.18', 'Room B.3.19', 'Room B.3.20', 'Room B.3.21']

Libraries = [['Central Library','centralLibrary',0.65], ['Library ECE','eceLibrary',0.65]]

Restauarnts = [['Central Restaurant','restaurant',0.75]]

Buildings = [['New Building ECE','building',['Level 00', 'Level 01', 'Level 02', 'Level 03'], ['ECE0.png', 'ECE1.png', 'ECE2.png', 'ECE3.png'], "\"assets/floors/Building.png\"", "[77,-5,1.6]", "0.92"],]
#Keyword(building: 'New Building ECE', name: 'Room 1.1.1', halfscreen: _floor1)
#Keyword(building: 'Central Library',name: 'Central Library',halfscreen: const PlaceBottomSheet(type: PlaceType.centralLibrary,title: 'Central Library',)
#Keyword(building: 'New Building ECE',name: 'New Building Electrical and Computer Engineering (ECE)',halfscreen: const PlaceBottomSheet(type: PlaceType.building,title: 'New Building ECE',levelNames: ['Level 00', 'Level 01', 'Level 02', 'Level 03'],floorImages: ['ECE0.png', 'ECE1.png', 'ECE2.png', 'ECE3.png'],),)

Output = """
import 'package:flutter/material.dart';
import 'place_detail_sheets.dart';
import 'building.dart';


class Keyword {
  final String name;
  final Widget halfscreen;
  final String building;

  Keyword({
    required this.building,
    required this.name,
    required this.halfscreen,
  });
}

const _floor1 = BuildingFloorPlanSheet(
    title: 'Floor 1 New Building ECE',
    floorImage: 'ECE1.png',
  );

const _floor0 = BuildingFloorPlanSheet(
    title: 'Floor 0 New Building ECE',
    floorImage: 'ECE0.png',
  );

const _floor2 = BuildingFloorPlanSheet(
    title: 'Floor 2 New Building ECE',
    floorImage: 'ECE2.png',
  );

const _floor3 = BuildingFloorPlanSheet(
    title: 'Floor 3 New Building ECE',
    floorImage: 'ECE3.png',
    );

final List<Keyword> keywordsList = [
  
"""

def translate(text: str) -> str:
    old = text
    text = text.replace('Room', 'Αίθουσα')
    text = text.replace('Amphitheater', 'Αμφιθέατρο')
    text = text.replace('Amph', 'Αμφ')
    text = text.replace('Central Library', 'Κεντρική Βιβλιοθήκη')
    text = text.replace('Central Restaurant', 'Εστιατόριο (Λέσχη)')
    text = text.replace('Library ECE', 'Βιβλιοθήκη ΗΥΜΜΥ')
    text = text.replace('New Building ECE', 'Νέο Κτίριο ΗΥΜΜΥ')
    if old != text:
        return text
    return ""
#name: 'Central Library'

for library in Libraries:
    Output += f"Keyword(building: '{library[0]}',name: '{library[0]}',halfscreen: const PlaceBottomSheet(type: PlaceType.{library[1]},title: '{library[0]}',coef: {library[2]}),),\n"
    Output += f"Keyword(building: '{library[0]}',name: '{translate(library[0])}',halfscreen: const PlaceBottomSheet(type: PlaceType.{library[1]},title: '{library[0]}',coef: {library[2]}),),\n"

for restaurant in Restauarnts:
    Output += f"Keyword(building: '{restaurant[0]}',name: '{restaurant[0]}',halfscreen: const PlaceBottomSheet(type: PlaceType.{restaurant[1]},title: '{restaurant[0]}',coef: {restaurant[2]}),),\n"
    Output += f"Keyword(building: '{restaurant[0]}',name: '{translate(restaurant[0])}',halfscreen: const PlaceBottomSheet(type: PlaceType.{restaurant[1]},title: '{restaurant[0]}',coef: {restaurant[2]}),),\n"

#      'buildingImageAsset': "assets/floors/Building.png",
#      'buildingImageTransform': [77,-5,1.6],
#      'emoji': '🏢⚡',
#      'coef': 0.92

for building in Buildings:
    Output += f"Keyword(building: '{building[0]}',name: '{building[0]}',halfscreen: const PlaceBottomSheet(type: PlaceType.building,title: '{building[0]}',levelNames: {building[2]},floorImages: {building[3]}, buildingImageAsset: {building[4]}, buildingImageTransform: {building[5]}, coef: {building[6]}),),\n"
    Output += f"Keyword(building: '{building[0]}',name: '{translate(building[0])}',halfscreen: const PlaceBottomSheet(type: PlaceType.building,title: '{building[0]}',levelNames: {building[2]},floorImages: {building[3]}, buildingImageAsset: {building[4]}, buildingImageTransform: {building[5]}, coef: {building[6]}),),\n"

building = ' (New Building ECE)'
for room in ECE_zero:
    Output += f"Keyword(building: 'New Building ECE', name: '{room+building}', halfscreen: _floor0),\n"
    Output += f"Keyword(building: 'New Building ECE', name: '{translate(room+building)}', halfscreen: _floor0),\n"

for room in ECE_firstA+ECE_firstB+ECE_firstG:
    Output += f"Keyword(building: 'New Building ECE', name: '{room+building}', halfscreen: _floor1),\n"
    Output += f"Keyword(building: 'New Building ECE', name: '{translate(room+building)}', halfscreen: _floor1),\n"
for room in ECE_secondA+ECE_secondB+ECE_secondG:
    Output += f"Keyword(building: 'New Building ECE', name: '{room+building}', halfscreen: _floor2),\n"
    Output += f"Keyword(building: 'New Building ECE', name: '{translate(room+building)}', halfscreen: _floor2),\n"

for room in ECE_thirdB:
    Output += f"Keyword(building: 'New Building ECE', name: '{room+building}', halfscreen: _floor3),\n"
    Output += f"Keyword(building: 'New Building ECE', name: '{translate(room+building)}', halfscreen: _floor3),\n"
Output += "];"

#export it to ntua_map/lib/map_page/SearchKeys.dart even if the file doesnt exist and overwrite its content
with open('../ntua_map/lib/map_page/SearchKeys.dart', "w", encoding="utf-8", newline="\n") as f:
    f.write(Output)