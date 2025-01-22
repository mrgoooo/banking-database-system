import { useState, useEffect } from "react";

const CarouselDefault = () => {
  const [currentIndex, setCurrentIndex] = useState(0);

  // Zmiana slajdu
  const [summarize, setSummarize] = useState([]);

  const fetchSummarize = async () => {
    try {
      const response = await fetch("http://localhost:5000/api/get-summarize");
      const data = await response.json();

      if (response.ok) {
        console.log(typeof data[0]);
        let summarizee_to_string = data[0].toString();
        console.log(typeof data[0].toString());
        setSummarize(summarizee_to_string.split(", "));
      } else {
        console.log("Nie dział");
      }
    } catch (err) {
      console.error("Błąd:", err);
    }
  };

  const slides = summarize;
  const totalSlides = slides.length;

  const changeSlide = (direction) => {
    if (direction === "next") {
      setCurrentIndex((prevIndex) => (prevIndex + 1) % totalSlides);
    } else if (direction === "prev") {
      setCurrentIndex(
        (prevIndex) => (prevIndex - 1 + totalSlides) % totalSlides
      );
    }
  };

  useEffect(() => {
    fetchSummarize();
  }, []);

  return (
    <div className="relative w-full h-full bg-slate-500 overflow-hidden rounded-lg flex items-center">
      <div
        className="flex transition-transform duration-500 ease-in-out"
        style={{ transform: `translateX(-${currentIndex * 100}%)` }}
      >
        {slides.map((slide, index) => (
          <div
            key={index}
            className="w-full flex-shrink-0 h-full flex items-center justify-center text-white text-xl font-semibold"
          >
            {slide}
          </div>
        ))}
      </div>
      <button
        onClick={() => changeSlide("prev")}
        className="absolute top-1/2 left-4 transform -translate-y-1/2 bg-white p-2 rounded-full shadow-lg hover:bg-gray-200"
      >
        &#10094;
      </button>
      <button
        onClick={() => changeSlide("next")}
        className="absolute top-1/2 right-4 transform -translate-y-1/2 bg-white p-2 rounded-full shadow-lg hover:bg-gray-200"
      >
        &#10095;
      </button>
    </div>
  );
};

export default CarouselDefault;
