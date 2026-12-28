import 'package:material_ui/material_ui.dart';

import '../game/cafe_game_controller.dart';
import '../models/game_models.dart';
import '../models/shop_catalog.dart';

enum _ItemFilter { all, unowned, owned }

/// スキル強化（4種）＋キッチン小物・カフェ内装・アバター（10カテゴリ×10種＝100種）ショップモーダル
class CafeShopModal extends StatefulWidget {
  const CafeShopModal({
    super.key,
    required this.controller,
  });

  final CafeGameController controller;

  @override
  State<CafeShopModal> createState() => _CafeShopModalState();
}

class _CafeShopModalState extends State<CafeShopModal> {
  // null のときは「スキル強化」タブ、それ以外は10カテゴリのいずれか
  ShopCategory? _selectedCategory = ShopCategory.avatarHead;
  _ItemFilter _filter = _ItemFilter.all;

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final ownedTotal = controller.collectionCount;
    final totalCatalog = ShopCatalog.allItems.length;
    final selectedCategory = _selectedCategory;

    return ColoredBox(
      color: CafePalette.darkNavyDeep.withValues(alpha: 0.70),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Container(
            width: double.infinity,
            constraints: const BoxConstraints(maxHeight: 590),
            decoration: BoxDecoration(
              color: CafePalette.pastelCream,
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: CafePalette.hudGold, width: 3.0),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.45),
                  blurRadius: 16,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: <Widget>[
                _ShopHeader(
                  coins: controller.coins,
                  ownedTotal: ownedTotal,
                  totalCatalog: totalCatalog,
                  onClose: controller.closeShop,
                ),
                const SizedBox(height: 6),
                _CategoryTabStrip(
                  selectedCategory: selectedCategory,
                  ownedIds: controller.storage.ownedItemIds,
                  onSelect: (ShopCategory? cat) {
                    setState(() => _selectedCategory = cat);
                  },
                ),
                if (selectedCategory != null) ...<Widget>[
                  const SizedBox(height: 6),
                  _FilterBar(
                    category: selectedCategory,
                    currentFilter: _filter,
                    onFilterChanged: (_ItemFilter f) {
                      setState(() => _filter = f);
                    },
                  ),
                ],
                const SizedBox(height: 6),
                Expanded(
                  child: selectedCategory == null
                      ? _SkillsUpgradeList(controller: controller)
                      : _CollectionItemList(
                          controller: controller,
                          category: selectedCategory,
                          filter: _filter,
                        ),
                ),
                ListenableBuilder(
                  listenable: controller.ads,
                  builder: (BuildContext context, _) {
                    if (!controller.ads.isRewardedReady) {
                      return const SizedBox.shrink();
                    }
                    return Padding(
                      padding: const EdgeInsets.fromLTRB(12, 4, 12, 2),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            controller.earnCoinsWithRewardedAd();
                          },
                          icon: const Icon(Icons.play_circle_fill_rounded, size: 18),
                          label: const Text(
                            '広告を見てコイン +30 🪙',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: CafePalette.hudGold,
                            foregroundColor: CafePalette.textBrown,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: const BorderSide(
                                color: CafePalette.outlineBrown,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
                  child: _ShopCloseButton(onPressed: controller.closeShop),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopHeader extends StatelessWidget {
  const _ShopHeader({
    required this.coins,
    required this.ownedTotal,
    required this.totalCatalog,
    required this.onClose,
  });

  final int coins;
  final int ownedTotal;
  final int totalCatalog;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final progress = totalCatalog > 0 ? (ownedTotal / totalCatalog).clamp(0.0, 1.0) : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: <Color>[CafePalette.hudPinkLight, CafePalette.hudPink],
        ),
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              const Expanded(
                child: Text(
                  '👑 王さまカフェ SHOP',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: Colors.white,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: CafePalette.darkNavy,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: CafePalette.hudGold, width: 1.4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    const Icon(
                      Icons.monetization_on_rounded,
                      size: 14,
                      color: CafePalette.hudGold,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatCoins(coins),
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        color: CafePalette.hudGoldLight,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              GestureDetector(
                onTap: onClose,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.25),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close_rounded, size: 17, color: Colors.white),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              Text(
                '図鑑 $ownedTotal / $totalCatalog種',
                style: const TextStyle(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFFFEF9C3),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 7,
                    backgroundColor: CafePalette.darkNavyDeep.withValues(alpha: 0.45),
                    valueColor: const AlwaysStoppedAnimation<Color>(CafePalette.hudGoldLight),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'スコア +$ownedTotal%',
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CategoryTabStrip extends StatelessWidget {
  const _CategoryTabStrip({
    required this.selectedCategory,
    required this.ownedIds,
    required this.onSelect,
  });

  final ShopCategory? selectedCategory;
  final Set<String> ownedIds;
  final ValueChanged<ShopCategory?> onSelect;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        children: <Widget>[
          _CategoryPill(
            label: '⚡ スキル強化',
            selected: selectedCategory == null,
            onTap: () => onSelect(null),
          ),
          const SizedBox(width: 6),
          for (final cat in ShopCategory.values) ...<Widget>[
            _CategoryPill(
              label: '${cat.emoji} ${cat.label} (${_countOwned(cat)}/10)',
              selected: selectedCategory == cat,
              onTap: () => onSelect(cat),
            ),
            const SizedBox(width: 6),
          ],
        ],
      ),
    );
  }

  int _countOwned(ShopCategory cat) {
    int count = 0;
    for (final item in ShopCatalog.itemsIn(cat)) {
      if (ownedIds.contains(item.id)) count++;
    }
    return count;
  }
}

class _CategoryPill extends StatelessWidget {
  const _CategoryPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? CafePalette.hudPink : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? CafePalette.hudGold : CafePalette.pinkShelf,
            width: selected ? 1.8 : 1.3,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10.8,
            fontWeight: FontWeight.w900,
            color: selected ? Colors.white : CafePalette.textBrown,
          ),
        ),
      ),
    );
  }
}

class _FilterBar extends StatelessWidget {
  const _FilterBar({
    required this.category,
    required this.currentFilter,
    required this.onFilterChanged,
  });

  final ShopCategory category;
  final _ItemFilter currentFilter;
  final ValueChanged<_ItemFilter> onFilterChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
            decoration: BoxDecoration(
              color: CafePalette.pinkShelf.withValues(alpha: 0.7),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              category.group,
              style: const TextStyle(
                fontSize: 9.5,
                fontWeight: FontWeight.w900,
                color: CafePalette.textBrown,
              ),
            ),
          ),
          const Spacer(),
          _MiniFilterChip(
            label: 'すべて',
            active: currentFilter == _ItemFilter.all,
            onTap: () => onFilterChanged(_ItemFilter.all),
          ),
          const SizedBox(width: 4),
          _MiniFilterChip(
            label: '未所持',
            active: currentFilter == _ItemFilter.unowned,
            onTap: () => onFilterChanged(_ItemFilter.unowned),
          ),
          const SizedBox(width: 4),
          _MiniFilterChip(
            label: '所持済',
            active: currentFilter == _ItemFilter.owned,
            onTap: () => onFilterChanged(_ItemFilter.owned),
          ),
        ],
      ),
    );
  }
}

class _MiniFilterChip extends StatelessWidget {
  const _MiniFilterChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: active ? CafePalette.darkNavy : Colors.white,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: active ? CafePalette.hudGold : CafePalette.pinkShelf,
            width: 1.2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 9.5,
            fontWeight: FontWeight.w800,
            color: active ? CafePalette.hudGoldLight : CafePalette.textBrown,
          ),
        ),
      ),
    );
  }
}

class _SkillsUpgradeList extends StatelessWidget {
  const _SkillsUpgradeList({required this.controller});

  final CafeGameController controller;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      itemCount: ShopUpgradeType.values.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (BuildContext context, int index) {
        final type = ShopUpgradeType.values[index];
        return _SkillUpgradeTile(
          type: type,
          level: controller.storage.levelOf(type),
          coins: controller.coins,
          onBuy: () => controller.buyUpgrade(type),
        );
      },
    );
  }
}

class _SkillUpgradeTile extends StatelessWidget {
  const _SkillUpgradeTile({
    required this.type,
    required this.level,
    required this.coins,
    required this.onBuy,
  });

  final ShopUpgradeType type;
  final int level;
  final int coins;
  final VoidCallback onBuy;

  @override
  Widget build(BuildContext context) {
    final isMax = level >= type.maxLevel;
    final cost = type.costForLevel(level);
    final canBuy = !isMax && coins >= cost;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: CafePalette.pinkShelf, width: 1.5),
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: CafePalette.strawberryPink,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(type.icon, size: 20, color: CafePalette.hudPink),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  '${type.title}  Lv.$level/${type.maxLevel}',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w900,
                    color: CafePalette.textBrown,
                  ),
                ),
                Text(
                  type.subtitle,
                  style: const TextStyle(
                    fontSize: 9.8,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF785A4D),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          _CoinActionPill(
            label: isMax ? 'MAX' : '$cost',
            showCoinIcon: !isMax,
            bgColor: isMax
                ? CafePalette.boosterGreenDark
                : (canBuy ? CafePalette.darkNavy : const Color(0xFFCBD5E1)),
            textColor: isMax
                ? Colors.white
                : (canBuy ? CafePalette.hudGoldLight : CafePalette.textBrown),
            borderColor: canBuy ? CafePalette.hudGold : CafePalette.outlineBrown,
            onTap: canBuy ? onBuy : null,
          ),
        ],
      ),
    );
  }
}

class _CollectionItemList extends StatelessWidget {
  const _CollectionItemList({
    required this.controller,
    required this.category,
    required this.filter,
  });

  final CafeGameController controller;
  final ShopCategory category;
  final _ItemFilter filter;

  @override
  Widget build(BuildContext context) {
    final allInCat = ShopCatalog.itemsIn(category);
    final items = allInCat.where((ShopItem item) {
      final owned = controller.storage.ownsItem(item.id);
      switch (filter) {
        case _ItemFilter.all:
          return true;
        case _ItemFilter.unowned:
          return !owned;
        case _ItemFilter.owned:
          return owned;
      }
    }).toList(growable: false);

    if (items.isEmpty) {
      return const Center(
        child: Text(
          '該当するアイテムがありません🍓',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: Color(0xFF8C6854),
          ),
        ),
      );
    }

    final equippedId = controller.storage.equippedByCategory[category];

    return ListView.separated(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      itemCount: items.length,
      separatorBuilder: (_, _) => const SizedBox(height: 7),
      itemBuilder: (BuildContext context, int index) {
        final item = items[index];
        final owned = controller.storage.ownsItem(item.id);
        final equipped = equippedId == item.id;
        return _CollectionItemTile(
          item: item,
          owned: owned,
          equipped: equipped,
          canAfford: controller.coins >= item.price,
          onBuy: () => controller.buyShopItem(item),
          onToggleEquip: () => controller.toggleEquipShopItem(item),
        );
      },
    );
  }
}

class _CollectionItemTile extends StatelessWidget {
  const _CollectionItemTile({
    required this.item,
    required this.owned,
    required this.equipped,
    required this.canAfford,
    required this.onBuy,
    required this.onToggleEquip,
  });

  final ShopItem item;
  final bool owned;
  final bool equipped;
  final bool canAfford;
  final VoidCallback onBuy;
  final VoidCallback onToggleEquip;

  @override
  Widget build(BuildContext context) {
    final stars = '★' * item.rarity;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
      decoration: BoxDecoration(
        color: equipped ? const Color(0xFFFFFBEB) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: equipped ? CafePalette.hudGold : CafePalette.pinkShelf,
          width: equipped ? 2.2 : 1.4,
        ),
      ),
      child: Row(
        children: <Widget>[
          // アイテムカラープレビュー＆アイコン
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: <Color>[item.primaryColor, item.accentColor],
              ),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: CafePalette.outlineBrown, width: 1.2),
            ),
            child: Icon(
              item.icon,
              size: 20,
              color: _iconContrastColor(item.primaryColor),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      stars,
                      style: const TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.w900,
                        color: CafePalette.hudGoldDark,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        item.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 11.2,
                          fontWeight: FontWeight.w900,
                          color: CafePalette.textBrown,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  item.description,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 9.2,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF785A4D),
                    height: 1.22,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          if (owned)
            _CoinActionPill(
              label: equipped ? '装備中 ✓' : '装備する',
              showCoinIcon: false,
              bgColor: equipped ? CafePalette.boosterGreenDark : CafePalette.hudPink,
              textColor: Colors.white,
              borderColor: equipped ? CafePalette.hudGoldLight : CafePalette.hudGold,
              onTap: onToggleEquip,
            )
          else
            _CoinActionPill(
              label: '${item.price}',
              showCoinIcon: true,
              bgColor: canAfford ? CafePalette.darkNavy : const Color(0xFFCBD5E1),
              textColor: canAfford ? CafePalette.hudGoldLight : CafePalette.textBrown,
              borderColor: canAfford ? CafePalette.hudGold : CafePalette.outlineBrown,
              onTap: canAfford ? onBuy : null,
            ),
        ],
      ),
    );
  }

  Color _iconContrastColor(Color bg) {
    return bg.computeLuminance() > 0.58 ? CafePalette.textBrown : Colors.white;
  }
}

class _CoinActionPill extends StatelessWidget {
  const _CoinActionPill({
    required this.label,
    required this.showCoinIcon,
    required this.bgColor,
    required this.textColor,
    required this.borderColor,
    required this.onTap,
  });

  final String label;
  final bool showCoinIcon;
  final Color bgColor;
  final Color textColor;
  final Color borderColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: borderColor, width: 1.4),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            if (showCoinIcon) ...<Widget>[
              Icon(
                Icons.monetization_on_rounded,
                size: 13,
                color: onTap != null ? CafePalette.hudGold : const Color(0xFF64748B),
              ),
              const SizedBox(width: 3),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 10.2,
                fontWeight: FontWeight.w900,
                color: textColor,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShopCloseButton extends StatelessWidget {
  const _ShopCloseButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 42,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[CafePalette.hudPinkLight, CafePalette.hudPink],
          ),
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: CafePalette.hudGold, width: 2.2),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(21),
            onTap: onPressed,
            child: const Center(
              child: Text(
                'もどる（カフェに反映）',
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.w900,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

String _formatCoins(int value) {
  final s = value.toString();
  final buf = StringBuffer();
  for (int i = 0; i < s.length; i++) {
    final revIdx = s.length - i;
    buf.write(s[i]);
    if (revIdx > 1 && revIdx % 3 == 1) {
      buf.write(',');
    }
  }
  return buf.toString();
}
