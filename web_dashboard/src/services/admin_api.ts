import axios from 'axios';

const BASE_URL = 'http://localhost:8080/api/v1';

export const apiClient = axios.create({
  baseURL: BASE_URL,
  headers: {
    'Content-Type': 'application/json',
  },
});

// Interceptor to inject JWT token
apiClient.interceptors.request.use((config) => {
  const token = localStorage.getItem('zve_admin_token');
  if (token && config.headers) {
    config.headers.Authorization = `Bearer ${token}`;
  }
  return config;
}, (error) => {
  return Promise.reject(error);
});

// Mock Data Provider for Frontend Offline/Demo Mode
export const mockData = {
  getStats: () => ({
    totalFinesIssued: 2480,
    totalRevenueZMW: 854000,
    activeOfficers: 14,
    unresolvedComplaints: 3,
    complianceRate: 98.4,
    revenueByDay: [
      { day: 'Mon', revenue: 45000 },
      { day: 'Tue', revenue: 62000 },
      { day: 'Wed', revenue: 58000 },
      { day: 'Thu', revenue: 71000 },
      { day: 'Fri', revenue: 95000 },
      { day: 'Sat', revenue: 110000 },
      { day: 'Sun', revenue: 85000 },
    ],
    finesByOffense: [
      { name: 'Speeding', value: 1200 },
      { name: 'Seatbelt', value: 650 },
      { name: 'Road Tax', value: 430 },
      { name: 'Drunk Driving', value: 200 },
    ]
  }),
  
  getTariffs: () => [
    { offense_id: 'TS001', amount: 300, description: 'Exceeding Speed Limit' },
    { offense_id: 'TS002', amount: 150, description: 'Failure to Wear Seatbelt' },
    { offense_id: 'TS003', amount: 500, description: 'Expired Vehicle License (Road Tax)' },
    { offense_id: 'TS004', amount: 1000, description: 'Driving Under Influence of Alcohol' }
  ],
  
  getComplaints: () => [
    {
      id: '1',
      officer_man: 'MAN1001',
      complaint_type: 'Bribery Solicitation',
      description: 'Officer stopped vehicle and requested money to skip seatbelt check.',
      evidence_link: 'audio_nrc_1001.mp3',
      timestamp: '2026-06-04 10:15:30',
      status: 'PENDING'
    },
    {
      id: '2',
      officer_man: 'MAN1002',
      complaint_type: 'Unprofessional Conduct',
      description: 'Officer was shouting and refused to show identification badge.',
      evidence_link: '',
      timestamp: '2026-06-03 14:22:11',
      status: 'PENDING'
    },
    {
      id: '3',
      officer_man: 'MAN1001',
      complaint_type: 'Illegal Detention',
      description: 'Detained for over 45 minutes on side of Great East Road without citation.',
      evidence_link: 'image_evidence_1.png',
      timestamp: '2026-06-03 08:04:12',
      status: 'UNDER_INVESTIGATION'
    }
  ],

  getAuditLogs: () => [
    {
      id: '1',
      timestamp: '2026-06-04 13:00:22',
      event_type: 'IDENTITY_VERIFICATION',
      actor: 'MAN1001',
      details: 'Identity verification for NRC: 112233/11/1. Result: APPROVED (Confidence: 98.2%)',
      prev_hash: '0000000000000000000000000000000000000000000000000000000000000000',
      record_hash: '3a55e1b21b92a40e1f6e0b74cf025178651a0e1cbb7a1a01c801e0a29b4e7a2b',
      verification: 'VERIFIED'
    },
    {
      id: '2',
      timestamp: '2026-06-04 13:05:44',
      event_type: 'FINE_ISSUANCE',
      actor: 'MAN1001',
      details: 'Issued fine of ZMW 300 to NRC 112233/11/1 for TS001 (Plate: ALR 2948)',
      prev_hash: '3a55e1b21b92a40e1f6e0b74cf025178651a0e1cbb7a1a01c801e0a29b4e7a2b',
      record_hash: 'f00b74cf025178651a0e1cbb7a1a01c801e0a29b4e7a2b84d28aa0e71912a20b12',
      verification: 'VERIFIED'
    },
    {
      id: '3',
      timestamp: '2026-06-04 13:10:12',
      event_type: 'COMPLAINT_SUBMITTED',
      actor: 'CITIZEN',
      details: 'Registered complaint type: Bribery Solicitation against officer MAN: MAN1001',
      prev_hash: 'f00b74cf025178651a0e1cbb7a1a01c801e0a29b4e7a2b84d28aa0e71912a20b12',
      record_hash: 'c801e0a29b4e7a2b84d28aa0e71912a20b12912401c71912a20b12bc1b21f41913',
      verification: 'VERIFIED'
    }
  ]
};
