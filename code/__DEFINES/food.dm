#define MEAT 		(1<<0)
#define VEGETABLES 	(1<<1)
#define RAW 		(1<<2)
#define JUNKFOOD 	(1<<3)
#define GRAIN 		(1<<4)
#define FRUIT 		(1<<5)
#define DAIRY 		(1<<6)
#define FRIED 		(1<<7)
#define ALCOHOL 	(1<<8)
#define SUGAR 		(1<<9)
#define GROSS 		(1<<10)
#define TOXIC 		(1<<11)
#define PINEAPPLE	(1<<12)
#define BREAKFAST	(1<<13)
#define CLOTH 		(1<<14)

#define DRINK_NICE	1
#define DRINK_GOOD	2
#define DRINK_VERYGOOD	3
#define DRINK_FANTASTIC	4
#define FOOD_AMAZING 5

// Shared by food status effects and item examine, which cannot read initial list values.
#define GOOD_SNACK_STATS list(STATKEY_WIL = 1)
#define GREAT_SNACK_STATS list(STATKEY_CON = 1, STATKEY_WIL = 1)
#define GOOD_MEAL_STATS list(STATKEY_CON = 1)
#define GREAT_MEAL_STATS list(STATKEY_CON = 1, STATKEY_WIL = 1)

#define FARE_IMPOVERISHED 1
#define FARE_POOR 2
#define FARE_NEUTRAL 3
#define FARE_FINE 4
#define FARE_LAVISH 5

#define CULINARY_FAVOURITE_FOOD "Favourite Food"
#define CULINARY_FAVOURITE_DRINK "Favourite Drink"
#define CULINARY_HATED_FOOD "Hated Food"
#define CULINARY_HATED_DRINK "Hated Drink"
