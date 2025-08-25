import requests
from bs4 import BeautifulSoup
import json

# Simple OLX Car Cover Scraper
url = "https://www.olx.in/items/q-car-cover"

headers = {
    'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
}

try:
    # Get the webpage
    response = requests.get(url, headers=headers)
    soup = BeautifulSoup(response.text, 'html.parser')
    
    # Find all listing links
    listings = []
    links = soup.find_all('a', href=True)
    
    for link in links:
        href = link.get('href')
        if href and '/item/' in href:
            title = link.get_text(strip=True)
            if title and len(title) > 10:  # Filter out empty/short titles
                listings.append({
                    'title': title,
                    'url': f"https://www.olx.in{href}" if not href.startswith('http') else href
                })
    
    # Remove duplicates
    seen_urls = set()
    unique_listings = []
    for item in listings:
        if item['url'] not in seen_urls:
            seen_urls.add(item['url'])
            unique_listings.append(item)
    
    # Save to file
    with open('car_covers.json', 'w') as f:
        json.dump(unique_listings, f, indent=2)
    
    print(f"Found {len(unique_listings)} car cover listings")
    print("Results saved to 'car_covers.json'")
    
    # Show first 5 results
    for i, item in enumerate(unique_listings[:5], 1):
        print(f"{i}. {item['title'][:50]}...")

except Exception as e:
    print(f"Error: {e}")
    print("Try running: pip install requests beautifulsoup4")