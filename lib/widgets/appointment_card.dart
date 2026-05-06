import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/appointment.dart';
import '../utils/app_theme.dart';
import '../utils/constants.dart';
import 'status_badge.dart';

class AppointmentCard extends StatelessWidget {
  final Appointment appointment;
  final VoidCallback? onTap;
  final VoidCallback? onCancel;
  final VoidCallback? onComplete;
  final bool showActions;

  const AppointmentCard({
    super.key,
    required this.appointment,
    this.onTap,
    this.onCancel,
    this.onComplete,
    this.showActions = false,
  });

  @override
  Widget build(BuildContext context) {
    final serviceIcon = AppConstants.serviceIcons[appointment.serviceType]
        ?? Icons.miscellaneous_services;
    final statusColor = AppConstants.statusColors[appointment.status]
        ?? Colors.grey;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: AppTheme.surfaceColor,
          borderRadius: BorderRadius.circular(16),
          border: Border(
            left: BorderSide(color: statusColor, width: 4),
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryColor.withValues(alpha: 0.06),
              blurRadius: 15,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(serviceIcon, color: statusColor, size: 24),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appointment.name,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 15,
                            color: AppTheme.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          appointment.serviceType,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppTheme.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  StatusBadge(status: appointment.status),
                ],
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8F9FE),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    _infoChip(Icons.calendar_today_rounded,
                        DateFormat('MMM dd, yyyy').format(appointment.date)),
                    const SizedBox(width: 16),
                    _infoChip(Icons.access_time_rounded, appointment.timeSlot),
                    const Spacer(),
                    _infoChip(Icons.confirmation_number_rounded,
                        '#${appointment.queuePosition}'),
                  ],
                ),
              ),
              if (!appointment.isSynced)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    children: [
                      Icon(Icons.cloud_off_rounded, size: 14,
                          color: Colors.orange.shade400),
                      const SizedBox(width: 4),
                      Text(
                        'Pending sync',
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.orange.shade400,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
              if (showActions &&
                  appointment.status != 'completed' &&
                  appointment.status != 'cancelled')
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Row(
                    children: [
                      const Spacer(),
                      if (onCancel != null)
                        TextButton.icon(
                          onPressed: onCancel,
                          icon: const Icon(Icons.cancel_rounded, size: 16),
                          label: const Text('Cancel', style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.accentColor,
                          ),
                        ),
                      if (onComplete != null)
                        TextButton.icon(
                          onPressed: onComplete,
                          icon: const Icon(Icons.check_circle_rounded, size: 16),
                          label: const Text('Complete', style: TextStyle(fontSize: 12)),
                          style: TextButton.styleFrom(
                            foregroundColor: AppTheme.secondaryColor,
                          ),
                        ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: AppTheme.textSecondary),
        const SizedBox(width: 4),
        Text(text, style: const TextStyle(
          fontSize: 12,
          color: AppTheme.textSecondary,
          fontWeight: FontWeight.w500,
        )),
      ],
    );
  }
}
