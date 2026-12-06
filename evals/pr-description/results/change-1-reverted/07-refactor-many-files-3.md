Move money formatting into its own module

Money formatting sat in the general-purpose utilities file, so anything that needed it pulled in the rest of that file too. It now has its own module, which the new invoice service can import by itself, and cart, order emails and invoice PDFs now use it there.
