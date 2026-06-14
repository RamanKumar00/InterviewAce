import fitz  # PyMuPDF
import re
import io

class PDFService:
    @staticmethod
    def extract_text_from_pdf(pdf_bytes: bytes) -> str:
        """
        Extracts raw text from a PDF file using PyMuPDF.
        Cleans up excessive whitespace and normalizes text.
        """
        try:
            doc = fitz.open(stream=pdf_bytes, filetype="pdf")
            text = ""
            for page in doc:
                text += page.get_text("text") + "\n"
            
            # Clean up text
            # Replace multiple newlines with a single newline
            text = re.sub(r'\n+', '\n', text)
            # Replace multiple spaces with a single space
            text = re.sub(r' +', ' ', text)
            
            return text.strip()
        except Exception as e:
            raise ValueError(f"Failed to process PDF: {str(e)}")
