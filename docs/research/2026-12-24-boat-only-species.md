# Which marine fish are boat-only at piers and shore spots, 2026-12-24

Piers and spots with no launch took every fish in their marine area. Question: does WDFW support leaving halibut or spot shrimp off them?

## Halibut: yes, Areas 6, 7 and 9 (`"boatOnly": true`)

- Area 9, <https://wdfw.wa.gov/fishing/locations/marine-areas/admiralty-inlet>: "Admiralty Bay Halibut are fished for in 90 to 150 feet of water by jigging and weighted baits. Accessible by Boat Species: Pacific Halibut". Also "halibut are caught every year at locations including Mid-Channel Bank and along the outer edges of Admiralty and Mutiny bays".
- Area 6, <https://wdfw.wa.gov/fishing/locations/marine-areas/east-juan-de-fuca-strait>: "31 - 36 Bank Halibut are fished here by using jigs or weighted baits. Accessible by Boat Species: Pacific Halibut".
- Area 7, <https://wdfw.wa.gov/fishing/locations/marine-areas/san-juan-islands>: "Halibut are found on deeper underwater banks and sloping dropoffs, particularly in the Strait of Juan de Fuca and Strait of Georgia"; "Hein Bank is a popular location for halibut fishing in depths up to 300 feet of water". The boat is implied by the offshore banks, not stated.

No page says halibut cannot be caught from a pier. The flag means WDFW describes it as a boat fishery.

The other halibut rows (Areas 1 to 5) are not flagged: no pier or launch-free site matches those areas, so the flag would do nothing.

## Spot shrimp: no, left as it is

- <https://wdfw.wa.gov/species-habitats/species/pandalus-platyceros>: "no more than four shrimp pots per boat". That is a limit, not a statement that shrimp are fished only from boats.
- Private guides give 200 to 300 feet, but no WDFW page read here does. Areas 7 and 12 keep the row at piers until one is found.

Second pass, same day, still not enough to flag the row:

- <https://wdfw.wa.gov/fishing/commercial/shrimp/puget-sound/spot-shrimp-pot>: "Fishing depths range from 90 to 450 feet with an average depth of 300 feet." That is the commercial fishery.
- <https://wdfw.wa.gov/newsroom/news-release/recreational-spot-shrimp-fishery-open-may-21-many-puget-sound-marine-areas>: advice on launching, boat ramps and vessels, nothing about piers.
- Not read: WDFW's post for recreational shrimpers, <https://wdfw.medium.com/spot-on-advice-for-puget-sound-shrimpers-35280e000a10>, which refuses automated fetches (403). It is the likeliest place for a plain statement. If it has one, add `"boatOnly": true` to the Spot Shrimp rows in Areas 7 and 12, then rebuild `typical.js`.

## Cross-check on the pier pages

42 of WDFW's 63 pier pages were read (`/places-to-go/fishing-piers/<name>`; the other 21 did not answer to a guessed address). None mentions halibut or shrimp. Control: 18 of the 42 mention squid.
