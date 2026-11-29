categories = {}

category_names = {
  "Дивани" => "Sofas",
  "Ліжка" => "Beds",
  "Столи" => "Tables",
  "Стільці" => "Chairs",
  "Шафи" => "Wardrobes",
  "Крісла" => "Armchairs"
}

category_names.each do |old_name, name|
  category = Category.find_by(name: old_name) ||
             Category.find_or_initialize_by(name: name)

  category.update!(name: name)
  categories[name] = category
end

products = [
  ["Sofas", "Диван Nordic", "Nordic Sofa",
   "Modern three-seater sofa inspired by Scandinavian design.", 18999, 8],

  ["Sofas", "Диван Comfort", "Comfort Sofa",
   "Comfortable convertible sofa for your living room.", 24500, 5],

  ["Beds", "Ліжко Dream", "Dream Bed",
   "Elegant double bed with a soft upholstered headboard.", 15999, 7],

  ["Beds", "Ліжко Royal", "Royal Bed",
   "Premium double bed with a luxurious modern design.", 22999, 4],

  ["Tables", "Стіл Loft", "Loft Dining Table",
   "Industrial-style dining table with a wooden tabletop.", 7499, 12],

  ["Tables", "Стіл Urban", "Urban Desk",
   "Minimalist writing desk designed for your workspace.", 5999, 10],

  ["Chairs", "Стілець Classic", "Classic Chair",
   "Comfortable dining chair made from natural wood.", 2499, 24],

  ["Chairs", "Стілець Milano", "Milano Chair",
   "Stylish chair with premium soft upholstery.", 3299, 18],

  ["Wardrobes", "Шафа Space", "Space Wardrobe",
   "Spacious three-door wardrobe with practical storage.", 13999, 6],

  ["Wardrobes", "Шафа Modern", "Modern Wardrobe",
   "Minimalist sliding-door wardrobe for modern interiors.", 19999, 3],

  ["Armchairs", "Крісло Relax", "Relax Armchair",
   "Comfortable armchair designed for everyday relaxation.", 8499, 9],

  ["Armchairs", "Крісло Oslo", "Oslo Armchair",
   "Designer armchair inspired by Scandinavian interiors.", 10999, 5]
]

products.each do |category, old_name, name, description, price, stock|
  product = categories[category].products.find_by(name: old_name) ||
            categories[category].products.find_or_initialize_by(name: name)

  product.assign_attributes(
    name: name,
    description: description,
    price: price,
    stock: stock
  )

  product.save!
end

puts "Categories: #{Category.count}"
puts "Products: #{Product.count}"