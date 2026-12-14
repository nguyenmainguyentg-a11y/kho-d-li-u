using System;
using System.Collections.Generic;
using System.Globalization;
using System.Linq;
using System.Text;

namespace NepXanh.Models
{
    public static class Display
    {
        public static string Money(int amount) => amount.ToString("N0", CultureInfo.GetCultureInfo("vi-VN")) + " đ";

        public static string SearchText(string value)
        {
            var text = (value ?? "").Trim().ToLowerInvariant().Replace('đ','d').Normalize(NormalizationForm.FormD);
            return new string(text.Where(c => CharUnicodeInfo.GetUnicodeCategory(c) != UnicodeCategory.NonSpacingMark).ToArray());
        }
    }

    public class MenuPage
    {
        public List<Taste> Tastes { get; set; }
        public List<Drink> Drinks { get; set; }
        public int? TasteId { get; set; }
        public string Query { get; set; }
    }

    public class CartItem
    {
        public int DrinkId { get; set; }
        public string SizeCode { get; set; }
        public string Name { get; set; }
        public string Photo { get; set; }
        
        public int UnitPrice { get; set; }
        public int Quantity { get; set; }
        public int Amount => UnitPrice * Quantity;

        public static CartItem From(Drink drink, CupSize size, int quantity)
        {
            if (drink == null || !drink.Active || quantity < 1 || quantity > 99) return null;
            if (size == null) return null;
            return new CartItem
            {
                DrinkId = drink.Id, SizeCode = size.Code, Quantity = quantity,
                Name = drink.Name, Photo = drink.Photo, 
                UnitPrice = drink.Price + size.Surcharge
            };
        }
    }

    public class Cart
    {
        public List<CartItem> Items { get; } = new List<CartItem>();
        public Guid RequestId { get; private set; } = Guid.NewGuid();
        public int Total => Items.Sum(i => i.Amount);
        public int Count => Items.Sum(i => i.Quantity);

        public CartItem Find(int id, string sizeCode) =>
            Items.SingleOrDefault(i => i.DrinkId == id && i.SizeCode == sizeCode);

        public void Changed() { RequestId = Guid.NewGuid(); }

        // Kiểm tra từng dòng với giá hiện tại trước khi lưu đơn.
        public bool Matches(List<Drink> drinks, List<CupSize> sizes)
        {
            foreach (var line in Items)
            {
                var drink = drinks.SingleOrDefault(d => d.Id == line.DrinkId);
                var fresh = CartItem.From(drink, sizes.SingleOrDefault(s => s.Code == line.SizeCode), line.Quantity);
                if (fresh == null || fresh.UnitPrice != line.UnitPrice ||
                    fresh.Name != line.Name || fresh.SizeCode != line.SizeCode) return false;
            }
            return true;
        }
    }
}
