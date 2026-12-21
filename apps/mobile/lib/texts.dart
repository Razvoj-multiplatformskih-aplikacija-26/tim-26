import 'package:blocs/blocs.dart';
import 'package:domain/domain.dart';
import 'package:network_status/network_status.dart';
import 'package:use_cases/use_cases.dart';

String statusLabel(ShoppingListStatus status) {
  return switch (status) {
    ShoppingListStatus.preparing => 'U pripremi',
    ShoppingListStatus.ready => 'Spremna za kupovinu',
    ShoppingListStatus.shopping => 'Kupovina u toku',
    ShoppingListStatus.completed => 'Završena',
  };
}

/// Ista poruka bez obzira da li je pravilo proverio klijent ili server:
/// server salje samo kod i granice, a tekst pravi aplikacija.
String errorMessage(DomainError error) {
  return switch (error) {
    ListNameEmpty() => 'Unesite naziv liste.',
    ListNameTooLong(:final max) => 'Naziv može imati najviše $max znakova.',
    QuantityNotANumber() => 'Količina mora biti ceo broj.',
    QuantityOutOfRange(:final min, :final max) =>
      'Količina mora biti od $min do $max.',
    ItemTotalTooLarge(:final total, :final max) =>
      'Na listi bi bilo $total komada, a najviše je $max. '
          'Neko je možda već dodao isti proizvod.',
    NotAMember() => 'Niste član ove liste.',
    ListIsCompleted() => 'Lista je završena i ne može da se menja.',
    InvalidTransition() => 'Lista ne može da pređe u to stanje.',
    ListHasNoItems() => 'Dodajte bar jednu stavku da bi lista bila spremna.',
    ListNotInShopping() =>
      'Proizvodi se označavaju kao kupljeni dok je kupovina u toku.',
    ItemNotFound() => 'Stavka ne postoji na listi.',
    PriceNotANumber() => 'Cena mora biti ceo broj.',
    PriceOutOfRange(:final min, :final max) =>
      'Cena mora biti od $min do $max dinara.',
    InvalidPriceTransition() => 'Status cene ne može da se promeni.',
    NotAllowed() => 'Ova akcija vam nije dozvoljena.',
    NotFound() => 'Traženi podatak više ne postoji.',
  };
}

String noticeMessage(Notice notice) {
  return switch (notice) {
    Notice.refused =>
      'Server nije dozvolio ovu akciju. Prikazani su najnoviji podaci.',
    Notice.unreachable =>
      'Server nije dostupan. Proverite vezu i pokušajte ponovo.',
    Notice.serverError => 'Došlo je do greške na serveru. Pokušajte ponovo.',
    Notice.priceReported => 'Hvala! Cena je poslata na proveru.',
    Notice.pricesImported => 'Cene su preuzete.',
  };
}

String formatDateAndTime(DateTime time) {
  final local = time.toLocal();
  String two(int number) => number.toString().padLeft(2, '0');
  return '${two(local.day)}.${two(local.month)}. u '
      '${two(local.hour)}:${two(local.minute)}';
}

String freshnessMessage(DateTime refreshedAt, Notice? failure) {
  final time = 'Poslednje osvežavanje: ${formatDateAndTime(refreshedAt)}';
  return switch (failure) {
    null => time,
    Notice.unreachable => 'Server nije dostupan. $time',
    _ => 'Osvežavanje nije uspelo. $time',
  };
}

String rejectionMessage(
  RejectedOperation rejection,
  List<ShoppingList> lists,
  Catalog catalog,
) {
  final operation = rejection.operation;
  final product =
      catalog.products
          .where((candidate) => candidate.id == operation.productId)
          .firstOrNull
          ?.name ??
      'proizvod';
  final list = lists
      .where((candidate) => candidate.id == operation.listId)
      .firstOrNull
      ?.name;
  final change = switch (operation) {
    AddProduct(:final quantity) => 'dodato: $product, $quantity kom',
    MarkBought(bought: true) => 'kupljeno: $product',
    MarkBought(bought: false) => 'nije kupljeno: $product',
  };
  final where = list == null ? '' : ' na listi „$list“';
  final reason = switch (rejection.reason) {
    final error? => errorMessage(error),
    null => 'Razlog nije poznat ovoj verziji aplikacije.',
  };
  return 'Server nije prihvatio izmenu ($change)$where. $reason '
      'Prikazano je stanje sa servera.';
}

String? networkMessage(Network network) => switch (network) {
  Network.offline =>
    'Nema mreže. Izmene se čuvaju na telefonu i šalju kada se veza vrati.',
  Network.online => 'Veza je ponovo uspostavljena. Šalju se izmene.',
  Network.unknown => null,
};

String signOutWarning(int waiting) =>
    'Neposlate izmene: $waiting. Ostaju na ovom telefonu i šalju se kada se '
    'ponovo prijavite istim nalogom, uz mrežu.';

String signOutMessage(SignOutReason? reason) {
  return switch (reason) {
    SignOutReason.roleNotAllowed =>
      'Mobilna aplikacija je za kupce. Administratori rade u backoffice-u.',
    SignOutReason.expired => 'Prijava je istekla. Prijavite se ponovo.',
    SignOutReason.unreachable =>
      'Server nije dostupan. Proverite vezu i pokušajte ponovo.',
    SignOutReason.loggedOut || null => '',
  };
}

/// Poruka za SnackBar posle akcije, ili null kada nema sta da se kaze.
String? announcement(ShoppingListsState state) {
  final (DomainError? error, Notice? notice) = switch (state) {
    ListsLoaded(:final error, :final notice) => (error, notice),
    ListsEmpty(:final error, :final notice) => (error, notice),
    _ => (null, null),
  };
  if (error != null) return errorMessage(error);
  if (notice != null) return noticeMessage(notice);
  return null;
}
