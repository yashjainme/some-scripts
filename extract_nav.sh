
echo "Downloading AMFI NAV data..."

# Download the data
curl -s "https://www.amfiindia.com/spages/NAVAll.txt" > nav_data.txt

# Check if download was successful
if [ ! -s nav_data.txt ]; then
    echo "Error: Failed to download data"
    exit 1
fi

echo "Processing data..."

# Create TSV file with header
echo -e "Scheme_Name\tNet_Asset_Value" > amfi_nav_data.tsv

# Process the file and extract scheme names and NAV values
# AMFI format: Scheme Code;ISIN Div Payout/ISIN Growth;ISIN Div Reinvestment;Scheme Name;Net Asset Value;Date
awk -F';' '
    NF >= 5 && $5 != "" && $4 != "" && $4 != "Scheme Name" {
        # Clean up scheme name and NAV
        scheme_name = $4
        nav_value = $5
        
        # Remove extra spaces
        gsub(/^[ \t]+|[ \t]+$/, "", scheme_name)
        gsub(/^[ \t]+|[ \t]+$/, "", nav_value)
        
        # Skip header lines and empty values
        if(scheme_name != "Scheme Name" && nav_value != "Net Asset Value" && nav_value ~ /^[0-9.]+$/) {
            print scheme_name "\t" nav_value
        }
    }
' nav_data.txt >> amfi_nav_data.tsv

# Count results
line_count=$(wc -l < amfi_nav_data.tsv)
data_count=$((line_count - 1))  # Subtract header

echo "Extraction complete!"
echo "Found $data_count mutual fund schemes"
echo "Data saved to: amfi_nav_data.tsv"
echo ""
echo "Preview (first 10 rows):"
head -n 11 amfi_nav_data.tsv | column -t -s $'\t'

# Cleanup
rm -f nav_data.txt