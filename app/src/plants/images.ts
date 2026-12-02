import { ImageSourcePropType } from 'react-native';

// Illustrationen aus Zweitblüte (von Marcel erstellt, zur Wiederverwendung freigegeben).
export const PLANT_IMAGE: Record<string, ImageSourcePropType> = {
  'progress-0': require('../../assets/plants/progress-0.png'),
  'progress-1': require('../../assets/plants/progress-1.png'),
  'progress-2': require('../../assets/plants/progress-2.png'),
  'progress-3': require('../../assets/plants/progress-3.png'),
  'progress-4': require('../../assets/plants/progress-4.png'),
  'program-basil': require('../../assets/plants/program-basil.png'),
  'program-herbs': require('../../assets/plants/program-herbs.png'),
  'program-lettuce': require('../../assets/plants/program-lettuce.png'),
  'program-general': require('../../assets/plants/program-general.png'),
};

export function planImage(key: string): ImageSourcePropType {
  return PLANT_IMAGE[key] ?? PLANT_IMAGE['program-general'];
}

// Wachstumsbild 0 (Saat) bis 4 (erntereif) nach dem Fortschritt bis zur Ernte.
export function progressImage(day: number, harvestFromDay: number): ImageSourcePropType {
  const step = Math.min(4, Math.floor((day / Math.max(1, harvestFromDay)) * 4));
  return PLANT_IMAGE[`progress-${step}`];
}
