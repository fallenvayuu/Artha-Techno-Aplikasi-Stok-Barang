import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../constants/app_constants.dart';
import '../../utils/formatters.dart';
import '../app_database.dart';

/// Ringkasan statistik servis untuk halaman Beranda.
class ServiceDashboardSummary {
  const ServiceDashboardSummary({
    required this.waitingCheckCount,
    required this.workingCount,
    required this.readyPickupCount,
    required this.overdueCount,
    required this.receivedTodayCount,
    required this.completedTodayCount,
    required this.cancelledTodayCount,
    required this.pickedUpCount,
  });

  final int waitingCheckCount; // diterima + proses_cek
  final int workingCount; // pengerjaan
  final int readyPickupCount; // selesai (belum diambil)
  final int overdueCount; // alarm aktif lewat batas
  final int receivedTodayCount;
  final int completedTodayCount;
  final int cancelledTodayCount;
  final int pickedUpCount;
}

/// Data lengkap hasil input pembuatan servis baru beserta log awalnya.
class CreateServiceResult {
  const CreateServiceResult({
    required this.order,
    required this.log,
  });

  final ServiceOrder order;
  final ServiceLog log;
}

/// Operasi database Drift untuk seluruh proses servis & riwayat perubahan status.
class ServiceDao {
  ServiceDao(this._db);
  final AppDatabase _db;
  static const _uuid = Uuid();

  Stream<List<ServiceOrder>> watchAllOrders() {
    return (_db.select(_db.serviceOrders)
          ..orderBy([
            (o) => OrderingTerm.desc(o.updatedAt),
            (o) => OrderingTerm.desc(o.id),
          ]))
        .watch();
  }

  Future<List<ServiceOrder>> getAllOrders() {
    return (_db.select(_db.serviceOrders)
          ..orderBy([
            (o) => OrderingTerm.desc(o.updatedAt),
            (o) => OrderingTerm.desc(o.id),
          ]))
        .get();
  }

  Future<List<ServiceOrder>> getActiveOrders() {
    return (_db.select(_db.serviceOrders)
          ..where(
            (o) => o.status.isNotIn([
              ServiceStatus.sudahDiambil.code,
              ServiceStatus.dibatalkan.code,
            ]),
          )
          ..orderBy([(o) => OrderingTerm.asc(o.receivedAt)]))
        .get();
  }

  Stream<ServiceOrder?> watchOrderById(int id) {
    return (_db.select(_db.serviceOrders)..where((o) => o.id.equals(id)))
        .watchSingleOrNull();
  }

  Future<ServiceOrder?> getOrderById(int id) {
    return (_db.select(_db.serviceOrders)..where((o) => o.id.equals(id)))
        .getSingleOrNull();
  }

  Future<ServiceOrder?> getOrderByUuid(String syncUuid) {
    return (_db.select(_db.serviceOrders)
          ..where((o) => o.syncUuid.equals(syncUuid)))
        .getSingleOrNull();
  }

  Stream<List<ServiceLog>> watchLogsForOrderUuid(String orderUuid) {
    return (_db.select(_db.serviceLogs)
          ..where((l) => l.serviceOrderUuid.equals(orderUuid))
          ..orderBy([
            (l) => OrderingTerm.desc(l.createdAt),
            (l) => OrderingTerm.desc(l.id),
          ]))
        .watch();
  }

  Future<List<ServiceLog>> getAllLogs() {
    return (_db.select(_db.serviceLogs)
          ..orderBy([(l) => OrderingTerm.desc(l.createdAt)]))
        .get();
  }

  Future<List<ServiceOrder>> getOrdersInRange({
    required DateTime start,
    required DateTime end,
  }) {
    final startDay = DateTime(start.year, start.month, start.day);
    final endDay = DateTime(end.year, end.month, end.day, 23, 59, 59, 999);
    return (_db.select(_db.serviceOrders)
          ..where(
            (o) => o.receivedAt.isBetweenValues(startDay, endDay),
          )
          ..orderBy([(o) => OrderingTerm.desc(o.receivedAt)]))
        .get();
  }

  /// Membuat data servis baru + otomatis mengatur jadwal alarm cek (2 & 3 hari)
  /// dan mencatat log pertama.
  Future<CreateServiceResult> createServiceOrder({
    required String customerName,
    required String customerPhone,
    required ServiceDeviceType deviceType,
    required String brandModel,
    String serialNumber = '',
    String accessories = '',
    String physicalCondition = '',
    required String complaint,
    int estimatedCost = 0,
    int internalCost = 0,
    String technicianName = '',
    String notes = '',
    required DateTime receivedAt,
    required DateTime checkAlarmAt,
    required DateTime checkFollowupAt,
    bool startCheckingImmediately = true,
    required User actor,
  }) async {
    final now = DateTime.now();
    final syncUuid = _uuid.v4();
    final code = AppFormatters.generateServiceCode(receivedAt, syncUuid);
    final initialStatus = startCheckingImmediately
        ? ServiceStatus.prosesCek
        : ServiceStatus.diterima;

    final orderId = await _db.into(_db.serviceOrders).insert(
          ServiceOrdersCompanion.insert(
            syncUuid: syncUuid,
            serviceCode: code,
            customerName: customerName.trim(),
            customerPhone: Value(customerPhone.trim()),
            deviceType: deviceType.code,
            brandModel: brandModel.trim(),
            serialNumber: Value(serialNumber.trim()),
            accessories: Value(accessories.trim()),
            physicalCondition: Value(physicalCondition.trim()),
            complaint: complaint.trim(),
            status: Value(initialStatus.code),
            estimatedCost: Value(estimatedCost),
            internalCost: Value(internalCost),
            technicianName: Value(technicianName.trim()),
            receivedByName: Value(actor.name),
            notes: Value(notes.trim()),
            receivedAt: receivedAt,
            checkStartedAt: Value(startCheckingImmediately ? receivedAt : null),
            checkAlarmAt: Value(checkAlarmAt),
            checkFollowupAt: Value(checkFollowupAt),
            createdAt: Value(now),
            updatedAt: Value(now),
          ),
        );

    final logUuid = _uuid.v4();
    final logId = await _db.into(_db.serviceLogs).insert(
          ServiceLogsCompanion.insert(
            syncUuid: logUuid,
            serviceOrderUuid: syncUuid,
            serviceCode: Value(code),
            fromStatus: const Value(''),
            toStatus: initialStatus.code,
            actorName: Value(actor.name),
            actorRole: Value(UserRole.fromCode(actor.role).label),
            note: Value(
              'Servis diterima (${deviceType.label} ${brandModel.trim()}). '
              'Alarm cek: ${AppFormatters.dateTime(checkAlarmAt)}.',
            ),
            createdAt: Value(now),
          ),
        );

    final order = await getOrderById(orderId);
    final log = await (_db.select(_db.serviceLogs)
          ..where((l) => l.id.equals(logId)))
        .getSingle();

    return CreateServiceResult(order: order!, log: log);
  }

  /// Memperbarui detail utama servis (tanpa mengubah riwayat lama).
  Future<CreateServiceResult> updateServiceDetails({
    required ServiceOrder existing,
    required String customerName,
    required String customerPhone,
    required ServiceDeviceType deviceType,
    required String brandModel,
    String serialNumber = '',
    String accessories = '',
    String physicalCondition = '',
    required String complaint,
    String diagnosis = '',
    String repairAction = '',
    int estimatedCost = 0,
    int finalCost = 0,
    int internalCost = 0,
    String technicianName = '',
    String notes = '',
    required DateTime receivedAt,
    required User actor,
  }) async {
    final now = DateTime.now();
    await (_db.update(_db.serviceOrders)
          ..where((o) => o.id.equals(existing.id)))
        .write(
      ServiceOrdersCompanion(
        customerName: Value(customerName.trim()),
        customerPhone: Value(customerPhone.trim()),
        deviceType: Value(deviceType.code),
        brandModel: Value(brandModel.trim()),
        serialNumber: Value(serialNumber.trim()),
        accessories: Value(accessories.trim()),
        physicalCondition: Value(physicalCondition.trim()),
        complaint: Value(complaint.trim()),
        diagnosis: Value(diagnosis.trim()),
        repairAction: Value(repairAction.trim()),
        estimatedCost: Value(estimatedCost),
        finalCost: Value(finalCost),
        internalCost: Value(internalCost),
        technicianName: Value(technicianName.trim()),
        notes: Value(notes.trim()),
        receivedAt: Value(receivedAt),
        updatedAt: Value(now),
      ),
    );

    final logId = await _db.into(_db.serviceLogs).insert(
          ServiceLogsCompanion.insert(
            syncUuid: _uuid.v4(),
            serviceOrderUuid: existing.syncUuid,
            serviceCode: Value(existing.serviceCode),
            fromStatus: Value(existing.status),
            toStatus: existing.status,
            actorName: Value(actor.name),
            actorRole: Value(UserRole.fromCode(actor.role).label),
            note: const Value('Data servis diperbarui.'),
            createdAt: Value(now),
          ),
        );

    final order = (await getOrderById(existing.id))!;
    final log = await (_db.select(_db.serviceLogs)
          ..where((l) => l.id.equals(logId)))
        .getSingle();
    return CreateServiceResult(order: order, log: log);
  }

  /// Mengubah status proses servis sekaligus menyetel alarm otomatis per tahap.
  Future<CreateServiceResult> transitionStatus({
    required ServiceOrder existing,
    required ServiceStatus nextStatus,
    required User actor,
    String? diagnosis,
    String? repairAction,
    int? estimatedCost,
    int? finalCost,
    int? internalCost,
    String? technicianName,
    String? paymentMethod,
    String? pickedUpBy,
    String? cancelReason,
    String? cancelNote,
    DateTime? customAlarmAt,
    DateTime? customFollowupAt,
    String? logNote,
  }) async {
    final now = DateTime.now();
    final prevStatus = ServiceStatus.fromCode(existing.status);

    DateTime? checkStartedAt = existing.checkStartedAt;
    DateTime? checkAlarmAt = existing.checkAlarmAt;
    DateTime? checkFollowupAt = existing.checkFollowupAt;
    DateTime? workStartedAt = existing.workStartedAt;
    DateTime? workDeadlineAt = existing.workDeadlineAt;
    DateTime? completedAt = existing.completedAt;
    DateTime? pickupDeadlineAt = existing.pickupDeadlineAt;
    DateTime? pickedUpAt = existing.pickedUpAt;
    DateTime? cancelledAt = existing.cancelledAt;

    var autoNote = logNote?.trim() ?? '';

    switch (nextStatus) {
      case ServiceStatus.diterima:
        checkAlarmAt = customAlarmAt ??
            existing.receivedAt
                .add(const Duration(days: AppConstants.checkAlarmDays));
        checkFollowupAt = customFollowupAt ??
            existing.receivedAt
                .add(const Duration(days: AppConstants.checkFollowupDays));
        if (autoNote.isEmpty) {
          autoNote =
              'Status dikembalikan ke Diterima. Alarm cek: ${AppFormatters.dateTime(checkAlarmAt)}.';
        }
        break;

      case ServiceStatus.prosesCek:
        checkStartedAt ??= now;
        checkAlarmAt = customAlarmAt ??
            now.add(const Duration(days: AppConstants.checkAlarmDays));
        checkFollowupAt = customFollowupAt ??
            now.add(const Duration(days: AppConstants.checkFollowupDays));
        if (autoNote.isEmpty) {
          autoNote =
              'Mulai proses cek. Alarm info customer: ${AppFormatters.dateTime(checkAlarmAt)} (batas ${AppFormatters.date(checkFollowupAt)}).';
        }
        break;

      case ServiceStatus.pengerjaan:
        workStartedAt = now;
        workDeadlineAt = customAlarmAt ??
            now.add(const Duration(days: AppConstants.workDeadlineDays));
        if (autoNote.isEmpty) {
          autoNote =
              'Masuk tahap pengerjaan. Alarm selesai (7 hari): ${AppFormatters.dateTime(workDeadlineAt)}.';
        }
        break;

      case ServiceStatus.selesai:
        completedAt = now;
        pickupDeadlineAt = customAlarmAt ??
            now.add(const Duration(days: AppConstants.pickupDeadlineDays));
        if (autoNote.isEmpty) {
          autoNote =
              'Servis selesai & siap diambil! Batas pengambilan (1 bulan): ${AppFormatters.date(pickupDeadlineAt)}.';
        }
        break;

      case ServiceStatus.sudahDiambil:
        completedAt ??= now;
        pickedUpAt = now;
        if (autoNote.isEmpty) {
          final who = (pickedUpBy ?? '').trim();
          autoNote = who.isNotEmpty
              ? 'Unit sudah diambil oleh $who (${paymentMethod ?? '-'}).'
              : 'Unit sudah diambil customer (${paymentMethod ?? '-'}).';
        }
        break;

      case ServiceStatus.dibatalkan:
        cancelledAt = now;
        final reason = (cancelReason ?? '').trim();
        final detail = (cancelNote ?? '').trim();
        if (autoNote.isEmpty) {
          autoNote = detail.isNotEmpty
              ? 'Servis dibatalkan (Cancel): $reason — $detail'
              : 'Servis dibatalkan (Cancel): $reason';
        }
        break;
    }

    await (_db.update(_db.serviceOrders)
          ..where((o) => o.id.equals(existing.id)))
        .write(
      ServiceOrdersCompanion(
        status: Value(nextStatus.code),
        diagnosis: diagnosis != null
            ? Value(diagnosis.trim())
            : const Value.absent(),
        repairAction: repairAction != null
            ? Value(repairAction.trim())
            : const Value.absent(),
        estimatedCost: estimatedCost != null
            ? Value(estimatedCost)
            : const Value.absent(),
        finalCost:
            finalCost != null ? Value(finalCost) : const Value.absent(),
        internalCost:
            internalCost != null ? Value(internalCost) : const Value.absent(),
        technicianName: technicianName != null
            ? Value(technicianName.trim())
            : const Value.absent(),
        paymentMethod: paymentMethod != null
            ? Value(paymentMethod.trim())
            : const Value.absent(),
        pickedUpBy: pickedUpBy != null
            ? Value(pickedUpBy.trim())
            : const Value.absent(),
        cancelReason: nextStatus == ServiceStatus.dibatalkan
            ? Value((cancelReason ?? '').trim())
            : const Value.absent(),
        cancelNote: nextStatus == ServiceStatus.dibatalkan
            ? Value((cancelNote ?? '').trim())
            : const Value.absent(),
        checkStartedAt: Value(checkStartedAt),
        checkAlarmAt: Value(checkAlarmAt),
        checkFollowupAt: Value(checkFollowupAt),
        workStartedAt: Value(workStartedAt),
        workDeadlineAt: Value(workDeadlineAt),
        completedAt: Value(completedAt),
        pickupDeadlineAt: Value(pickupDeadlineAt),
        pickedUpAt: Value(pickedUpAt),
        cancelledAt: Value(cancelledAt),
        updatedAt: Value(now),
      ),
    );

    final logId = await _db.into(_db.serviceLogs).insert(
          ServiceLogsCompanion.insert(
            syncUuid: _uuid.v4(),
            serviceOrderUuid: existing.syncUuid,
            serviceCode: Value(existing.serviceCode),
            fromStatus: Value(prevStatus.code),
            toStatus: nextStatus.code,
            actorName: Value(actor.name),
            actorRole: Value(UserRole.fromCode(actor.role).label),
            note: Value(autoNote),
            createdAt: Value(now),
          ),
        );

    final order = (await getOrderById(existing.id))!;
    final log = await (_db.select(_db.serviceLogs)
          ..where((l) => l.id.equals(logId)))
        .getSingle();
    return CreateServiceResult(order: order, log: log);
  }

  /// Mengubah jadwal alarm aktif pada unit servis secara manual (tanggal & jam).
  Future<CreateServiceResult> updateAlarmSchedule({
    required ServiceOrder existing,
    required DateTime newAlarmAt,
    DateTime? newFollowupAt,
    required User actor,
  }) async {
    final now = DateTime.now();
    final status = ServiceStatus.fromCode(existing.status);

    ServiceOrdersCompanion updateData;
    String label;

    if (status.isCheckingPhase) {
      final followup =
          newFollowupAt ?? newAlarmAt.add(const Duration(days: 1));
      updateData = ServiceOrdersCompanion(
        checkAlarmAt: Value(newAlarmAt),
        checkFollowupAt: Value(followup),
        updatedAt: Value(now),
      );
      label =
          'Jadwal alarm pengecekan diubah ke ${AppFormatters.dateTime(newAlarmAt)}.';
    } else if (status == ServiceStatus.pengerjaan) {
      updateData = ServiceOrdersCompanion(
        workDeadlineAt: Value(newAlarmAt),
        updatedAt: Value(now),
      );
      label =
          'Jadwal alarm selesai pengerjaan diubah ke ${AppFormatters.dateTime(newAlarmAt)}.';
    } else if (status == ServiceStatus.selesai) {
      updateData = ServiceOrdersCompanion(
        pickupDeadlineAt: Value(newAlarmAt),
        updatedAt: Value(now),
      );
      label =
          'Jadwal alarm pengambilan diubah ke ${AppFormatters.dateTime(newAlarmAt)}.';
    } else {
      throw StateError('Servis yang sudah ditutup tidak memiliki alarm aktif.');
    }

    await (_db.update(_db.serviceOrders)
          ..where((o) => o.id.equals(existing.id)))
        .write(updateData);

    final logId = await _db.into(_db.serviceLogs).insert(
          ServiceLogsCompanion.insert(
            syncUuid: _uuid.v4(),
            serviceOrderUuid: existing.syncUuid,
            serviceCode: Value(existing.serviceCode),
            fromStatus: Value(existing.status),
            toStatus: existing.status,
            actorName: Value(actor.name),
            actorRole: Value(UserRole.fromCode(actor.role).label),
            note: Value(label),
            createdAt: Value(now),
          ),
        );

    final order = (await getOrderById(existing.id))!;
    final log = await (_db.select(_db.serviceLogs)
          ..where((l) => l.id.equals(logId)))
        .getSingle();
    return CreateServiceResult(order: order, log: log);
  }

  /// Hapus data servis beserta riwayat log-nya (khusus Admin).
  Future<void> deleteOrderById(int id) async {
    final existing = await getOrderById(id);
    if (existing == null) return;
    await (_db.delete(_db.serviceLogs)
          ..where((l) => l.serviceOrderUuid.equals(existing.syncUuid)))
        .go();
    await (_db.delete(_db.serviceOrders)..where((o) => o.id.equals(id))).go();
  }

  /// Hapus data servis berdasarkan `syncUuid` (dipakai saat tombstone cloud diterima).
  Future<void> deleteOrderByUuid(String syncUuid) async {
    await (_db.delete(_db.serviceLogs)
          ..where((l) => l.serviceOrderUuid.equals(syncUuid)))
        .go();
    await (_db.delete(_db.serviceOrders)
          ..where((o) => o.syncUuid.equals(syncUuid)))
        .go();
  }

  /// Upsert dari Firebase Firestore (Last-Write-Wins berdasarkan `updatedAt`).
  Future<bool> upsertFromRemote(ServiceOrdersCompanion companion) async {
    final uuid = companion.syncUuid.value;
    final existing = await getOrderByUuid(uuid);
    final incomingUpdated = companion.updatedAt.present
        ? companion.updatedAt.value
        : DateTime.now();

    if (existing == null) {
      await _db
          .into(_db.serviceOrders)
          .insert(companion, mode: InsertMode.insertOrIgnore);
      return true;
    }

    if (incomingUpdated.isBefore(existing.updatedAt)) {
      return false;
    }

    await (_db.update(_db.serviceOrders)
          ..where((o) => o.syncUuid.equals(uuid)))
        .write(companion);
    return true;
  }

  /// Insert log dari Firebase secara idempoten.
  Future<void> insertLogFromRemote(ServiceLogsCompanion companion) async {
    await _db
        .into(_db.serviceLogs)
        .insert(companion, mode: InsertMode.insertOrIgnore);
  }
}
