/// Simple English / Hindi / Marathi translations. English text is the key,
/// so a missing translation simply shows English.
class Lang {
  static String current = 'en';
}

String tr(String english) {
  if (Lang.current == 'en') return english;
  final t = _t[english];
  if (t == null) return english;
  return Lang.current == 'hi' ? t[0] : t[1];
}

// [Hindi, Marathi]
const Map<String, List<String>> _t = {
  "& place order": ["और ऑर्डर करें", "आणि ऑर्डर द्या"],
  "(Using AI)": ["(AI से)", "(AI वापरून)"],
  "2 days ago": ["2 दिन पहले", "2 दिवसांपूर्वी"],
  "2% convenience fee": ["2% सुविधा शुल्क", "2% सुविधा शुल्क"],
  "3+ days ago": ["3+ दिन पहले", "3+ दिवसांपूर्वी"],
  "A key was built into this app with --dart-define. A key entered here replaces it.": [
    "इस ऐप में --dart-define से एक की पहले से है। यहाँ डाली गई की उसकी जगह लेगी।",
    "या ॲपमध्ये --dart-define ने की आधीच आहे. येथे टाकलेली की तिची जागा घेईल."
  ],
  "Accept": ["स्वीकारें", "स्वीकारा"],
  "Decline": ["मना करें", "नाकारा"],
  "ACCEPT": ["स्वीकारें", "स्वीकारा"],
  "AI assistant": ["AI सहायक", "AI सहाय्यक"],
  "AI assistant (Gemini key)": ["AI सहायक (Gemini की)", "AI सहाय्यक (Gemini की)"],
  "AI assistant for prices, selling and orders": [
    "भाव, बिक्री और ऑर्डर के लिए AI सहायक",
    "दर, विक्री आणि ऑर्डरसाठी AI सहाय्यक"
  ],
  "AI quality": ["AI गुणवत्ता", "AI गुणवत्ता"],
  "AI unavailable, showing a built-in answer": [
    "AI उपलब्ध नहीं, पहले से तैयार जवाब दिखा रहे हैं",
    "AI उपलब्ध नाही, तयार उत्तर दाखवत आहोत"
  ],
  "APMC": ["APMC", "APMC"],
  "APMC = wholesale rate at the Pune market yard. Farmlink = suggested price when you sell directly. Illustrative figures; check agmarknet.gov.in for official daily rates.":
      [
    "APMC = पुणे मंडी का थोक भाव। Farmlink = सीधे बेचने पर सुझाया दाम। आँकड़े उदाहरण हैं; रोज़ के आधिकारिक भाव agmarknet.gov.in पर देखें।",
    "APMC = पुणे बाजार समितीतील घाऊक दर. Farmlink = थेट विक्रीसाठी सुचवलेली किंमत. आकडे उदाहरणादाखल; अधिकृत रोजचे दर agmarknet.gov.in वर पहा."
  ],
  "About Farmlink": ["Farmlink के बारे में", "Farmlink बद्दल"],
  "Accepted by farmer": ["किसान ने स्वीकारा", "शेतकऱ्याने स्वीकारले"],
  "Account": ["खाता", "खाते"],
  "Active": ["चालू", "चालू"],
  "Add Product": ["माल जोड़ें", "माल जोडा"],
  "Add key": ["की जोड़ें", "की जोडा"],
  "Add product": ["माल जोड़ें", "माल जोडा"],
  "Add your produce in four simple steps": [
    "चार आसान चरणों में अपना माल जोड़ें",
    "चार सोप्या टप्प्यांत तुमचा माल जोडा"
  ],
  "All": ["सभी", "सर्व"],
  "All in the Bunch": ["पूरा गुच्छा", "संपूर्ण जुडी"],
  "Area / locality": ["इलाका / मोहल्ला", "भाग / परिसर"],
  "Ask Kisan Mitra": ["किसान मित्र से पूछें", "किसान मित्राला विचारा"],
  "Ask anything about farming or selling": [
    "खेती या बिक्री के बारे में कुछ भी पूछें",
    "शेती किंवा विक्रीबद्दल काहीही विचारा"
  ],
  "Avg rating": ["औसत रेटिंग", "सरासरी रेटिंग"],
  "Back": ["वापस", "मागे"],
  "Based on your stock, last 30 days of sales and this week's prices": [
    "आपके स्टॉक, पिछले 30 दिन की बिक्री और इस हफ्ते के भाव के आधार पर",
    "तुमचा साठा, मागील 30 दिवसांची विक्री आणि या आठवड्याच्या दरांवर आधारित"
  ],
  "Bill": ["बिल", "बिल"],
  "Bill summary": ["बिल का सारांश", "बिलाचा सारांश"],
  "Bunch": ["गुच्छा", "जुडी"],
  "Buy now": ["अभी खरीदें", "आता खरेदी करा"],
  "Buyer": ["खरीदार", "खरेदीदार"],
  "Buyers are still looking for it. Add fresh stock to keep earning.": [
    "खरीदार अभी भी इसे ढूँढ रहे हैं। कमाई जारी रखने के लिए ताज़ा स्टॉक जोड़ें।",
    "खरेदीदार अजूनही हे शोधत आहेत. कमाई चालू ठेवण्यासाठी ताजा साठा जोडा."
  ],
  "Can you deliver by tomorrow morning?": ["क्या कल सुबह तक पहुँचा सकते हैं?", "उद्या सकाळपर्यंत पोहोचवू शकाल का?"],
  "Can you give a better price for bulk?": [
    "ज़्यादा माल पर कुछ कम दाम देंगे?",
    "जास्त मालासाठी थोडी कमी किंमत द्याल का?"
  ],
  "Cancel": ["रद्द करें", "रद्द करा"],
  "Cancel order": ["ऑर्डर रद्द करें", "ऑर्डर रद्द करा"],
  "Cancel this order?": ["यह ऑर्डर रद्द करें?", "ही ऑर्डर रद्द करायची?"],
  "Cancelled": ["रद्द", "रद्द"],
  "Capture Live Photo for listing product": [
    "माल लिस्ट करने के लिए लाइव फोटो लें",
    "माल लिस्ट करण्यासाठी लाईव्ह फोटो घ्या"
  ],
  "Capture a live photo so buyers can see your produce": [
    "लाइव फोटो लें ताकि खरीदार आपका माल देख सकें",
    "लाईव्ह फोटो घ्या म्हणजे खरेदीदारांना तुमचा माल दिसेल"
  ],
  "Card": ["कार्ड", "कार्ड"],
  "Cash on delivery": ["डिलीवरी पर नकद", "डिलिव्हरीवर रोख"],
  "Check again": ["फिर से जाँचें", "पुन्हा तपासा"],
  "Check estimate Quality": ["गुणवत्ता जाँच", "गुणवत्ता तपासणी"],
  "Checked by Gemini AI": ["Gemini AI द्वारा जाँचा गया", "Gemini AI ने तपासले"],
  "Checking quality with AI...": ["AI से गुणवत्ता जाँच हो रही है...", "AI ने गुणवत्ता तपासत आहोत..."],
  "Choose from gallery": ["गैलरी से चुनें", "गॅलरीतून निवडा"],
  "Cloud mode (Firebase)": ["क्लाउड मोड (Firebase)", "क्लाउड मोड (Firebase)"],
  "Cloud mode: connected to Firebase. Farmers and buyers on different phones see each other.": [
    "क्लाउड मोड: Firebase से जुड़ा है। अलग-अलग फोन पर किसान और खरीदार एक-दूसरे को देखते हैं।",
    "क्लाउड मोड: Firebase शी जोडलेले. वेगवेगळ्या फोनवरील शेतकरी आणि खरेदीदार एकमेकांना दिसतात."
  ],
  "Commission": ["कमीशन", "कमिशन"],
  "Commission (adat)": ["कमीशन (आढ़त)", "कमिशन (अडत)"],
  "Completed": ["पूरे हुए", "पूर्ण"],
  "Connected": ["जुड़ा हुआ", "जोडलेले"],
  "Continue": ["आगे बढ़ें", "पुढे चला"],
  "Cost of cultivation": ["खेती की लागत", "लागवडीचा खर्च"],
  "Could not connect to the database": ["डेटाबेस से नहीं जुड़ सके", "डेटाबेसशी जोडता आले नाही"],
  "Could not place the order": ["ऑर्डर नहीं हो सका", "ऑर्डर देता आली नाही"],
  "Could not save": ["सेव नहीं हो सका", "सेव्ह करता आले नाही"],
  "Could not sign in": ["लॉग इन नहीं हो सका", "लॉग इन करता आले नाही"],
  "Cultivation": ["खेती", "लागवड"],
  "DECLINE": ["मना करें", "नाकारा"],
  "Debit / credit card": ["डेबिट / क्रेडिट कार्ड", "डेबिट / क्रेडिट कार्ड"],
  "Declined": ["मना किया", "नाकारले"],
  "Delete": ["हटाएँ", "काढून टाका"],
  "Delete this listing?": ["यह लिस्टिंग हटाएँ?", "ही लिस्टिंग काढायची?"],
  "Delivered": ["पहुँच गया", "पोहोचले"],
  "Delivery": ["डिलीवरी", "डिलिव्हरी"],
  "Delivery (paid by buyer)": ["डिलीवरी (खरीदार देगा)", "डिलिव्हरी (खरेदीदार भरेल)"],
  "Delivery within 24 hours": ["24 घंटे में डिलीवरी", "24 तासांत डिलिव्हरी"],
  "Demand is rising for {crop}": ["{crop} की माँग बढ़ रही है", "{crop} ची मागणी वाढत आहे"],
  "Demo buyer": ["डेमो खरीदार", "डेमो खरेदीदार"],
  "Demo farmer": ["डेमो किसान", "डेमो शेतकरी"],
  "Demo gateway: no money moves. Connect Razorpay or another gateway before going live.": [
    "डेमो गेटवे: कोई पैसा नहीं कटता। लाइव करने से पहले Razorpay या कोई और गेटवे जोड़ें।",
    "डेमो गेटवे: पैसे कापले जात नाहीत. लाईव्ह करण्यापूर्वी Razorpay किंवा दुसरा गेटवे जोडा."
  ],
  "Demo mode (data on this phone)": ["डेमो मोड (डेटा इसी फोन में)", "डेमो मोड (डेटा याच फोनवर)"],
  "Demo mode: data is saved on this phone. Set up Firebase to connect farmers and buyers on different phones.": [
    "डेमो मोड: डेटा इसी फोन में सेव है। अलग-अलग फोन पर किसान और खरीदार जोड़ने के लिए Firebase सेट करें।",
    "डेमो मोड: डेटा याच फोनवर सेव्ह आहे. वेगवेगळ्या फोनवरील शेतकरी आणि खरेदीदार जोडण्यासाठी Firebase सेट करा."
  ],
  "Description (optional)": ["विवरण (वैकल्पिक)", "वर्णन (ऐच्छिक)"],
  "Direct price uses Farmlink smart pricing. Buyers pay the doorstep delivery fee, so the farmer has no transport cost.":
      [
    "सीधा दाम Farmlink स्मार्ट प्राइसिंग से है। डिलीवरी शुल्क खरीदार देता है, इसलिए किसान का ढुलाई खर्च नहीं लगता।",
    "थेट किंमत Farmlink स्मार्ट प्राइसिंगवरून आहे. डिलिव्हरी शुल्क खरेदीदार भरतो, त्यामुळे शेतकऱ्याला वाहतूक खर्च नाही."
  ],
  "Doorstep delivery": ["घर तक डिलीवरी", "घरपोच डिलिव्हरी"],
  "Earlier offers": ["पुराने ऑफर", "जुन्या ऑफर"],
  "Edit": ["बदलें", "बदला"],
  "Edit listing": ["लिस्टिंग बदलें", "लिस्टिंग बदला"],
  "Enter a price per kg": ["प्रति kg दाम लिखें", "प्रति kg किंमत लिहा"],
  "Enter a valid 10-digit mobile number": ["सही 10 अंकों का मोबाइल नंबर लिखें", "योग्य 10 अंकी मोबाईल नंबर लिहा"],
  "Enter the quantity of product": ["माल की मात्रा लिखें", "मालाचे प्रमाण लिहा"],
  "Everything on this phone is replaced with the sample data.": [
    "इस फोन का सारा डेटा नमूना डेटा से बदल जाएगा।",
    "या फोनवरील सर्व डेटा नमुना डेटाने बदलला जाईल."
  ],
  "Expected within 24 hours of pickup": [
    "पिकअप के 24 घंटे में पहुँचने की उम्मीद",
    "पिकअपनंतर 24 तासांत पोहोचण्याची अपेक्षा"
  ],
  "Extra earning with Farmlink": ["Farmlink से अतिरिक्त कमाई", "Farmlink मुळे जादा कमाई"],
  "Farmer": ["किसान", "शेतकरी"],
  "Farmers and buyers share live data": [
    "किसान और खरीदार लाइव डेटा साझा करते हैं",
    "शेतकरी आणि खरेदीदार लाईव्ह डेटा शेअर करतात"
  ],
  "Farmers list produce with live photos, AI quality grading and smart pricing; buyers browse, negotiate and order with doorstep delivery within 24 hours.":
      [
    "किसान लाइव फोटो, AI गुणवत्ता ग्रेड और स्मार्ट दाम के साथ माल लिस्ट करते हैं; खरीदार देखते हैं, मोलभाव करते हैं और 24 घंटे में घर तक डिलीवरी के साथ ऑर्डर करते हैं।",
    "शेतकरी लाईव्ह फोटो, AI गुणवत्ता ग्रेड आणि स्मार्ट किंमतीसह माल लिस्ट करतात; खरेदीदार पाहतात, घासाघीस करतात आणि 24 तासांत घरपोच डिलिव्हरीसह ऑर्डर देतात."
  ],
  "Farmlink": ["Farmlink", "Farmlink"],
  "Farmlink fee (2%)": ["Farmlink शुल्क (2%)", "Farmlink शुल्क (2%)"],
  "Farmlink uses Google Gemini for the Kisan Mitra chatbot and the AI quality check. A free key is enough.": [
    "Farmlink किसान मित्र चैटबॉट और AI गुणवत्ता जाँच के लिए Google Gemini का उपयोग करता है। मुफ़्त की काफ़ी है।",
    "Farmlink किसान मित्र चॅटबॉट आणि AI गुणवत्ता तपासणीसाठी Google Gemini वापरते. मोफत की पुरेशी आहे."
  ],
  "Feedback": ["राय", "अभिप्राय"],
  "Fees paid": ["दिया गया शुल्क", "भरलेले शुल्क"],
  "Free pickup": ["मुफ़्त पिकअप", "मोफत पिकअप"],
  "Fresh from farms near Pune, delivered within 24 hours": [
    "पुणे के पास के खेतों से ताज़ा, 24 घंटे में डिलीवरी",
    "पुण्याजवळच्या शेतांतून ताजे, 24 तासांत डिलिव्हरी"
  ],
  "Freshness, packing, delivery...": ["ताज़गी, पैकिंग, डिलीवरी...", "ताजेपणा, पॅकिंग, डिलिव्हरी..."],
  "Gallery": ["गैलरी", "गॅलरी"],
  "Gemini API key": ["Gemini API की", "Gemini API की"],
  "Gemini connected. Kisan Mitra and the AI quality check are ready.": [
    "Gemini जुड़ गया। किसान मित्र और AI गुणवत्ता जाँच तैयार हैं।",
    "Gemini जोडले. किसान मित्र आणि AI गुणवत्ता तपासणी तयार आहेत."
  ],
  "Google Pay, PhonePe, Paytm, BHIM": ["Google Pay, PhonePe, Paytm, BHIM", "Google Pay, PhonePe, Paytm, BHIM"],
  "Grade": ["ग्रेड", "ग्रेड"],
  "Hamali / handling": ["हमाली / ढुलाई", "हमाली / हाताळणी"],
  "Harvested": ["तुड़ाई", "काढणी"],
  "Harvested {days} days ago and keeps about {shelf} days. Lower the price a little to clear it.": [
    "{days} दिन पहले तोड़ा गया और लगभग {shelf} दिन टिकता है। जल्दी बेचने के लिए दाम थोड़ा कम करें।",
    "{days} दिवसांपूर्वी काढले आणि सुमारे {shelf} दिवस टिकते. लवकर विकण्यासाठी किंमत थोडी कमी करा."
  ],
  "Hello, is your {crop} available? I need it for {area}.": [
    "नमस्ते, क्या आपका {crop} उपलब्ध है? मुझे {area} के लिए चाहिए।",
    "नमस्कार, तुमचा {crop} उपलब्ध आहे का? मला {area} साठी हवा आहे."
  ],
  "Hidden": ["छिपा", "लपवलेले"],
  "Home": ["होम", "होम"],
  "How do I get paid?": ["मुझे पैसे कैसे मिलेंगे?", "मला पैसे कसे मिळतील?"],
  "How do I list my produce?": ["अपना माल कैसे लिस्ट करूँ?", "माझा माल कसा लिस्ट करू?"],
  "How do I negotiate?": ["मोलभाव कैसे करूँ?", "घासाघीस कशी करू?"],
  "How to get a free key": ["मुफ़्त की कैसे पाएँ", "मोफत की कशी मिळवावी"],
  "How to store tomatoes?": ["टमाटर कैसे रखें?", "टोमॅटो कसे साठवावे?"],
  "How was your order?": ["आपका ऑर्डर कैसा रहा?", "तुमची ऑर्डर कशी होती?"],
  "I am a": ["मैं हूँ", "मी आहे"],
  "I buy vegetables": ["मैं सब्ज़ी खरीदता/खरीदती हूँ", "मी भाजीपाला खरेदी करतो/करते"],
  "I can give 5% off for 50 kg or more.": [
    "50 kg या ज़्यादा पर 5% छूट दे सकता हूँ।",
    "50 kg किंवा जास्तसाठी 5% सूट देऊ शकतो."
  ],
  "I grow and sell": ["मैं उगाता और बेचता हूँ", "मी पिकवतो आणि विकतो"],
  "Incoming Orders": ["आने वाले ऑर्डर", "येणाऱ्या ऑर्डर"],
  "Inventory Suggestion": ["स्टॉक सुझाव", "साठा सूचना"],
  "Is it available today?": ["क्या आज मिल जाएगा?", "आज मिळेल का?"],
  "Issues": ["कमियाँ", "त्रुटी"],
  "Items": ["माल", "माल"],
  "Key removed. Offline answers will be used.": [
    "की हटा दी गई। ऑफ़लाइन जवाब इस्तेमाल होंगे।",
    "की काढली. ऑफलाइन उत्तरे वापरली जातील."
  ],
  "Key saved, but the test failed": ["की सेव हुई, पर जाँच असफल रही", "की सेव्ह झाली, पण चाचणी अयशस्वी"],
  "Kisan Mitra": ["किसान मित्र", "किसान मित्र"],
  "Language": ["भाषा", "भाषा"],
  "Last 7 days": ["पिछले 7 दिन", "मागील 7 दिवस"],
  "Last Month's Revenue": ["पिछले महीने की कमाई", "मागील महिन्याची कमाई"],
  "List product": ["माल लिस्ट करें", "माल लिस्ट करा"],
  "List this produce": ["यह माल लिस्ट करें", "हा माल लिस्ट करा"],
  "Listing updated": ["लिस्टिंग अपडेट हुई", "लिस्टिंग अपडेट झाली"],
  "Listings": ["लिस्टिंग", "लिस्टिंग"],
  "Live": ["चालू", "चालू"],
  "Live MSP & Market": ["MSP और बाज़ार भाव", "MSP आणि बाजारभाव"],
  "Logistics Tracking": ["डिलीवरी ट्रैकिंग", "डिलिव्हरी ट्रॅकिंग"],
  "Low stock": ["कम स्टॉक", "कमी साठा"],
  "MSP": ["MSP", "MSP"],
  "Mandi vs selling directly on Farmlink": [
    "मंडी बनाम Farmlink पर सीधी बिक्री",
    "बाजार समिती विरुद्ध Farmlink वर थेट विक्री"
  ],
  "Mark as": ["चिह्नित करें", "नोंदवा"],
  "Market": ["बाज़ार", "बाजार"],
  "Market prices": ["बाज़ार भाव", "बाजारभाव"],
  "Market prices & MSP": ["बाज़ार भाव और MSP", "बाजारभाव आणि MSP"],
  "Message": ["संदेश", "संदेश"],
  "Message buyer": ["खरीदार को संदेश", "खरेदीदाराला संदेश"],
  "Messages": ["संदेश", "संदेश"],
  "Mobile app for direct market access for farmers. Smart India Hackathon 2024, problem statement 1637 (Agriculture, Food Tech & Rural Development).":
      [
    "किसानों के लिए सीधे बाज़ार तक पहुँच का मोबाइल ऐप। स्मार्ट इंडिया हैकथॉन 2024, समस्या 1637 (कृषि, फूड टेक और ग्रामीण विकास)।",
    "शेतकऱ्यांसाठी थेट बाजारपेठ मिळवून देणारे मोबाईल ॲप. स्मार्ट इंडिया हॅकेथॉन 2024, समस्या 1637 (कृषी, फूड टेक आणि ग्रामीण विकास)."
  ],
  "Mobile number": ["मोबाइल नंबर", "मोबाईल नंबर"],
  "Model": ["मॉडल", "मॉडेल"],
  "Most Sold Products monthly": ["इस महीने सबसे ज़्यादा बिके", "या महिन्यात सर्वाधिक विकलेले"],
  "My Orders": ["मेरे ऑर्डर", "माझ्या ऑर्डर"],
  "My price offers": ["मेरे दाम ऑफर", "माझ्या किंमत ऑफर"],
  "Namaste": ["नमस्ते", "नमस्कार"],
  "Namaste {name}! I am Kisan Mitra. Ask me about prices, selling, orders, payments or delivery, in English, हिंदी or मराठी.":
      [
    "नमस्ते {name}! मैं किसान मित्र हूँ। भाव, बिक्री, ऑर्डर, भुगतान या डिलीवरी के बारे में English, हिंदी या मराठी में पूछिए।",
    "नमस्कार {name}! मी किसान मित्र. दर, विक्री, ऑर्डर, पेमेंट किंवा डिलिव्हरीबद्दल English, हिंदी किंवा मराठीत विचारा."
  ],
  "Negotiate": ["मोलभाव", "घासाघीस"],
  "Negotiate from any product page": ["किसी भी प्रोडक्ट पेज से मोलभाव करें", "कोणत्याही प्रॉडक्ट पेजवरून घासाघीस करा"],
  "Negotiate product price": ["दाम पर मोलभाव", "किमतीची घासाघीस"],
  "Negotiate the price": ["दाम पर मोलभाव करें", "किमतीची घासाघीस करा"],
  "Negotiated price": ["तय दाम", "ठरलेली किंमत"],
  "New": ["नया", "नवीन"],
  "New order": ["नया ऑर्डर", "नवीन ऑर्डर"],
  "New price offer": ["नया दाम ऑफर", "नवीन किंमत ऑफर"],
  "New rating": ["नई रेटिंग", "नवीन रेटिंग"],
  "Newest": ["नए", "नवीन"],
  "No": ["नहीं", "नाही"],
  "No Gemini key yet: you will get a rough offline estimate. Add a free key for the full AI check.": [
    "अभी Gemini की नहीं है: मोटा ऑफ़लाइन अनुमान मिलेगा। पूरी AI जाँच के लिए मुफ़्त की जोड़ें।",
    "अजून Gemini की नाही: ढोबळ ऑफलाइन अंदाज मिळेल. पूर्ण AI तपासणीसाठी मोफत की जोडा."
  ],
  "No active orders. Browse fresh vegetables on the Home tab.": [
    "कोई चालू ऑर्डर नहीं। होम टैब पर ताज़ी सब्ज़ियाँ देखें।",
    "चालू ऑर्डर नाही. होम टॅबवर ताज्या भाज्या पहा."
  ],
  "No completed orders yet.": ["अभी कोई पूरा ऑर्डर नहीं।", "अजून पूर्ण ऑर्डर नाही."],
  "No conversations yet. Buyers can message you from your listings.": [
    "अभी कोई बातचीत नहीं। खरीदार आपकी लिस्टिंग से संदेश भेज सकते हैं।",
    "अजून संभाषण नाही. खरेदीदार तुमच्या लिस्टिंगवरून संदेश पाठवू शकतात."
  ],
  "No conversations yet. Send an enquiry from any product.": [
    "अभी कोई बातचीत नहीं। किसी भी प्रोडक्ट से पूछताछ भेजें।",
    "अजून संभाषण नाही. कोणत्याही प्रॉडक्टवरून चौकशी पाठवा."
  ],
  "No deliveries in progress.": ["कोई डिलीवरी चालू नहीं।", "कोणतीही डिलिव्हरी चालू नाही."],
  "No listings yet. Add your first product with a live photo.": [
    "अभी कोई लिस्टिंग नहीं। लाइव फोटो के साथ पहला माल जोड़ें।",
    "अजून लिस्टिंग नाही. लाईव्ह फोटोसह पहिला माल जोडा."
  ],
  "No notifications yet.": ["अभी कोई सूचना नहीं।", "अजून सूचना नाहीत."],
  "No past orders yet.": ["अभी कोई पुराना ऑर्डर नहीं।", "अजून जुन्या ऑर्डर नाहीत."],
  "No pending orders right now.": ["अभी कोई बाकी ऑर्डर नहीं।", "सध्या प्रलंबित ऑर्डर नाहीत."],
  "No price offers waiting.": ["कोई दाम ऑफर बाकी नहीं।", "कोणतीही किंमत ऑफर प्रलंबित नाही."],
  "No reviews yet. Be the first to rate after delivery.": [
    "अभी कोई समीक्षा नहीं। डिलीवरी के बाद सबसे पहले रेटिंग दें।",
    "अजून परीक्षण नाही. डिलिव्हरीनंतर पहिले रेटिंग द्या."
  ],
  "No sales this month yet": ["इस महीने अभी कोई बिक्री नहीं", "या महिन्यात अजून विक्री नाही"],
  "No sales yet today": ["आज अभी कोई बिक्री नहीं", "आज अजून विक्री नाही"],
  "No vegetables found in the photo. Please retake it.": [
    "फोटो में सब्ज़ी नहीं दिखी। कृपया फिर से लें।",
    "फोटोत भाजी दिसली नाही. कृपया पुन्हा घ्या."
  ],
  "Not set: offline answers only": ["सेट नहीं: सिर्फ़ ऑफ़लाइन जवाब", "सेट नाही: फक्त ऑफलाइन उत्तरे"],
  "Nothing matches. Try another vegetable.": [
    "कुछ नहीं मिला। दूसरी सब्ज़ी आज़माएँ।",
    "काही सापडले नाही. दुसरी भाजी शोधा."
  ],
  "Notifications": ["सूचनाएँ", "सूचना"],
  "Offer accepted": ["ऑफर स्वीकारा गया", "ऑफर स्वीकारली"],
  "Offer accepted. The buyer can now order at this price.": [
    "ऑफर स्वीकारा। खरीदार अब इस दाम पर ऑर्डर कर सकता है।",
    "ऑफर स्वीकारली. खरेदीदार आता या किमतीत ऑर्डर देऊ शकतो."
  ],
  "Offer declined": ["ऑफर मना हुआ", "ऑफर नाकारली"],
  "Offer sent. You will be notified when the farmer replies.": [
    "ऑफर भेजा गया। किसान के जवाब पर आपको सूचना मिलेगी।",
    "ऑफर पाठवली. शेतकऱ्याने उत्तर दिल्यावर सूचना मिळेल."
  ],
  "Offers": ["ऑफर", "ऑफर"],
  "Offline answers only. Tap to add a free Gemini key for full AI chat.": [
    "सिर्फ़ ऑफ़लाइन जवाब। पूरी AI बातचीत के लिए मुफ़्त Gemini की जोड़ने हेतु दबाएँ।",
    "फक्त ऑफलाइन उत्तरे. पूर्ण AI चॅटसाठी मोफत Gemini की जोडण्यास दाबा."
  ],
  "Offline estimate": ["ऑफ़लाइन अनुमान", "ऑफलाइन अंदाज"],
  "On the way": ["रास्ते में", "वाटेत"],
  "Onion price today?": ["आज प्याज का भाव?", "आज कांद्याचा दर?"],
  "Only about 6% of Indian farmers sell at MSP. Vegetables have no MSP; these are the government support prices for field crops, per quintal (100 kg).":
      [
    "भारत में सिर्फ़ लगभग 6% किसान MSP पर बेच पाते हैं। सब्ज़ियों पर MSP नहीं है; ये खेतों की फसलों के सरकारी समर्थन मूल्य हैं, प्रति क्विंटल (100 kg)।",
    "भारतात फक्त सुमारे 6% शेतकरी MSP ने विकू शकतात. भाज्यांना MSP नाही; हे शेतपिकांचे सरकारी हमीभाव आहेत, प्रति क्विंटल (100 kg)."
  ],
  "Only {kg} available": ["सिर्फ़ {kg} उपलब्ध", "फक्त {kg} उपलब्ध"],
  "Open aistudio.google.com/apikey and sign in with a Google account.": [
    "aistudio.google.com/apikey खोलें और Google खाते से लॉग इन करें।",
    "aistudio.google.com/apikey उघडा आणि Google खात्याने लॉग इन करा."
  ],
  "Order accepted": ["ऑर्डर स्वीकारा गया", "ऑर्डर स्वीकारली"],
  "Order accepted. Pickup will be arranged.": [
    "ऑर्डर स्वीकारा। पिकअप की व्यवस्था होगी।",
    "ऑर्डर स्वीकारली. पिकअपची व्यवस्था होईल."
  ],
  "Order at": ["इस दाम पर ऑर्डर", "या किमतीत ऑर्डर"],
  "Order cancelled": ["ऑर्डर रद्द", "ऑर्डर रद्द"],
  "Order declined": ["ऑर्डर मना हुआ", "ऑर्डर नाकारली"],
  "Order details": ["ऑर्डर विवरण", "ऑर्डर तपशील"],
  "Order not found": ["ऑर्डर नहीं मिला", "ऑर्डर सापडली नाही"],
  "Order of": ["ऑर्डर:", "ऑर्डर:"],
  "Order picked up": ["ऑर्डर उठा लिया गया", "ऑर्डर उचलली"],
  "Order placed": ["ऑर्डर दिया गया", "ऑर्डर दिली"],
  "Order placed!": ["ऑर्डर हो गया!", "ऑर्डर झाली!"],
  "Order update": ["ऑर्डर अपडेट", "ऑर्डर अपडेट"],
  "Ordered": ["ऑर्डर हुआ", "ऑर्डर झाली"],
  "Orders": ["ऑर्डर", "ऑर्डर"],
  "Out of stock": ["स्टॉक खत्म", "साठा संपला"],
  "Out of stock: {crop}": ["{crop} का स्टॉक खत्म", "{crop} चा साठा संपला"],
  "Paid": ["भुगतान हो गया", "पैसे दिले"],
  "Paid online": ["ऑनलाइन भुगतान", "ऑनलाइन पेमेंट"],
  "Past orders": ["पुराने ऑर्डर", "जुन्या ऑर्डर"],
  "Paste it below and tap Save & test.": [
    "उसे नीचे पेस्ट करें और Save & test दबाएँ।",
    "ती खाली पेस्ट करा आणि Save & test दाबा."
  ],
  "Pay": ["भुगतान करें", "पैसे भरा"],
  "Pay now": ["अभी भुगतान करें", "आता पैसे भरा"],
  "Pay the delivery partner": ["डिलीवरी वाले को भुगतान करें", "डिलिव्हरी करणाऱ्याला पैसे द्या"],
  "Pay with your UPI app": ["अपने UPI ऐप से भुगतान करें", "तुमच्या UPI ॲपने पैसे भरा"],
  "Pay with your card": ["अपने कार्ड से भुगतान करें", "तुमच्या कार्डने पैसे भरा"],
  "Payment modes": ["भुगतान के तरीके", "पेमेंटचे पर्याय"],
  "Pending": ["बाकी", "प्रलंबित"],
  "Picked fresh from the farm and delivered within 24 hours.": [
    "खेत से ताज़ा तोड़कर 24 घंटे में पहुँचाया जाता है।",
    "शेतातून ताजे काढून 24 तासांत पोहोचवले जाते."
  ],
  "Picked up from farm": ["खेत से उठाया गया", "शेतातून उचलले"],
  "Pickup tomorrow at 6 am.": ["कल सुबह 6 बजे पिकअप।", "उद्या सकाळी 6 वाजता पिकअप."],
  "Place Order": ["ऑर्डर करें", "ऑर्डर द्या"],
  "Place order": ["ऑर्डर करें", "ऑर्डर द्या"],
  "Please enter your location": ["कृपया अपनी जगह लिखें", "कृपया तुमचे ठिकाण लिहा"],
  "Please enter your name": ["कृपया अपना नाम लिखें", "कृपया तुमचे नाव लिहा"],
  "Powered by Google Gemini (free tier)": ["Google Gemini (मुफ़्त) द्वारा संचालित", "Google Gemini (मोफत) वर चालते"],
  "Price": ["दाम", "किंमत"],
  "Price is final, sorry.": ["दाम पक्का है, माफ़ कीजिए।", "किंमत ठरलेली आहे, माफ करा."],
  "Prices are up {pct}% this week and it is in season. Consider adding it to your listings.": [
    "इस हफ्ते दाम {pct}% बढ़े हैं और इसका मौसम है। इसे अपनी लिस्टिंग में जोड़ने पर विचार करें।",
    "या आठवड्यात दर {pct}% वाढले आहेत आणि हंगाम आहे. तुमच्या लिस्टिंगमध्ये जोडण्याचा विचार करा."
  ],
  "Product listed. Buyers can see it now.": [
    "माल लिस्ट हो गया। खरीदार अब देख सकते हैं।",
    "माल लिस्ट झाला. खरेदीदारांना आता दिसेल."
  ],
  "Profit": ["मुनाफा", "नफा"],
  "Profit calculator": ["मुनाफा कैलकुलेटर", "नफा कॅल्क्युलेटर"],
  "Pune APMC, updated": ["पुणे APMC, अपडेट", "पुणे APMC, अद्ययावत"],
  "Quality": ["गुणवत्ता", "गुणवत्ता"],
  "Quality check failed": ["गुणवत्ता जाँच असफल", "गुणवत्ता तपासणी अयशस्वी"],
  "Quantity": ["मात्रा", "प्रमाण"],
  "REVENUE GENERATED": ["कुल कमाई", "एकूण कमाई"],
  "Rate farmer & vegetables": ["किसान और सब्ज़ी को रेटिंग दें", "शेतकरी आणि भाजीला रेटिंग द्या"],
  "Rate this order": ["इस ऑर्डर को रेटिंग दें", "या ऑर्डरला रेटिंग द्या"],
  "Rating": ["रेटिंग", "रेटिंग"],
  "Remove key": ["की हटाएँ", "की काढा"],
  "Reset": ["रीसेट", "रीसेट"],
  "Reset demo data": ["डेमो डेटा रीसेट करें", "डेमो डेटा रीसेट करा"],
  "Reset demo data?": ["डेमो डेटा रीसेट करें?", "डेमो डेटा रीसेट करायचा?"],
  "Restock {crop} soon": ["{crop} जल्दी फिर से भरें", "{crop} चा साठा लवकर भरा"],
  "Restore the sample farmers, orders and offers": [
    "नमूना किसान, ऑर्डर और ऑफर वापस लाएँ",
    "नमुना शेतकरी, ऑर्डर आणि ऑफर परत आणा"
  ],
  "Retake live photo": ["लाइव फोटो फिर से लें", "लाईव्ह फोटो पुन्हा घ्या"],
  "Reviews": ["समीक्षाएँ", "परीक्षणे"],
  "Run flutterfire configure to connect phones": [
    "फोन जोड़ने के लिए flutterfire configure चलाएँ",
    "फोन जोडण्यासाठी flutterfire configure चालवा"
  ],
  "Running low": ["कम हो रहा है", "कमी होत आहे"],
  "SALES TODAY": ["आज की बिक्री", "आजची विक्री"],
  "Sale": ["बिक्री", "विक्री"],
  "Sales Analytics": ["बिक्री विश्लेषण", "विक्री विश्लेषण"],
  "Save": ["सेव करें", "सेव्ह करा"],
  "Save & test": ["सेव करें और जाँचें", "सेव्ह करा आणि तपासा"],
  "Save changes": ["बदलाव सेव करें", "बदल सेव्ह करा"],
  "Saved only on this device.": ["सिर्फ़ इसी फोन में सेव।", "फक्त याच फोनवर सेव्ह."],
  "Say hello": ["नमस्ते कहें", "नमस्कार म्हणा"],
  "Search vegetables": ["सब्ज़ी खोजें", "भाजी शोधा"],
  "Search vegetables, farmers or villages": ["सब्ज़ी, किसान या गाँव खोजें", "भाजी, शेतकरी किंवा गाव शोधा"],
  "Secure payment": ["सुरक्षित भुगतान", "सुरक्षित पेमेंट"],
  "Secure payment through a trusted gateway. The farmer gets the full amount.": [
    "भरोसेमंद गेटवे से सुरक्षित भुगतान। किसान को पूरी रकम मिलती है।",
    "विश्वासार्ह गेटवेद्वारे सुरक्षित पेमेंट. शेतकऱ्याला पूर्ण रक्कम मिळते."
  ],
  "See inventory suggestions": ["स्टॉक सुझाव देखें", "साठा सूचना पहा"],
  "Select the product to be added": ["जोड़ने के लिए माल चुनें", "जोडण्यासाठी माल निवडा"],
  "Sell your harvest directly to buyers. No middlemen.": [
    "अपनी उपज सीधे खरीदारों को बेचें। कोई बिचौलिया नहीं।",
    "तुमचे पीक थेट खरेदीदारांना विका. मध्यस्थ नाही."
  ],
  "Sell {crop} quickly": ["{crop} जल्दी बेचें", "{crop} लवकर विका"],
  "Send Enquiry": ["पूछताछ भेजें", "चौकशी पाठवा"],
  "Send offer": ["ऑफर भेजें", "ऑफर पाठवा"],
  "Shelf life": ["टिकाऊपन", "टिकण्याचा काळ"],
  "Sign out": ["लॉग आउट", "लॉग आउट"],
  "Similar produce sells near {price}/kg. A closer price brings more orders.": [
    "ऐसा माल लगभग {price}/kg में बिकता है। इसके पास दाम रखने से ज़्यादा ऑर्डर आएँगे।",
    "असा माल सुमारे {price}/kg ला विकला जातो. जवळची किंमत ठेवल्यास जास्त ऑर्डर येतील."
  ],
  "Single Vegetable": ["एक-एक सब्ज़ी", "सुटी भाजी"],
  "Smart Pricing": ["स्मार्ट दाम", "स्मार्ट किंमत"],
  "Sold out": ["बिक गया", "संपले"],
  "Sold today": ["आज बिका", "आज विकले"],
  "Source: CACP / Government of India notifications. Confirm current values before selling.": [
    "स्रोत: CACP / भारत सरकार की सूचनाएँ। बेचने से पहले मौजूदा दाम पक्का करें।",
    "स्रोत: CACP / भारत सरकारच्या सूचना. विक्रीपूर्वी सध्याचे दर खात्री करा."
  ],
  "Start the conversation": ["बातचीत शुरू करें", "संभाषण सुरू करा"],
  "Stock": ["स्टॉक", "साठा"],
  "Stock value": ["स्टॉक की कीमत", "साठ्याचे मूल्य"],
  "Stock, prices and freshness are all in a good range.": [
    "स्टॉक, दाम और ताज़गी सब ठीक हैं।",
    "साठा, किंमत आणि ताजेपणा सर्व योग्य आहे."
  ],
  "Submit": ["भेजें", "पाठवा"],
  "Suggested price": ["सुझाया दाम", "सुचवलेली किंमत"],
  "Suggested range": ["सुझाई सीमा", "सुचवलेली श्रेणी"],
  "Take a clear photo in daylight. The AI grades it like a mandi trader.": [
    "दिन की रोशनी में साफ़ फोटो लें। AI मंडी व्यापारी की तरह ग्रेड देता है।",
    "दिवसाच्या उजेडात स्पष्ट फोटो घ्या. AI बाजारातील व्यापाऱ्यासारखा ग्रेड देतो."
  ],
  'Tap "Create API key" and copy it.': [
    "\"Create API key\" दबाएँ और उसे कॉपी करें।",
    "\"Create API key\" दाबा आणि ती कॉपी करा."
  ],
  "Tap to capture a live photo": ["लाइव फोटो लेने के लिए दबाएँ", "लाईव्ह फोटो घेण्यासाठी दाबा"],
  "Thank you for your feedback!": ["आपकी राय के लिए धन्यवाद!", "तुमच्या अभिप्रायाबद्दल धन्यवाद!"],
  "Thank you!": ["धन्यवाद!", "धन्यवाद!"],
  "This listing is no longer available.": ["यह लिस्टिंग अब उपलब्ध नहीं है।", "ही लिस्टिंग आता उपलब्ध नाही."],
  "This month": ["इस महीने", "या महिन्यात"],
  "To be collected on delivery": ["डिलीवरी पर लिया जाएगा", "डिलिव्हरीवर घेतले जाईल"],
  "To pay": ["देय राशि", "भरायची रक्कम"],
  "Today": ["आज", "आज"],
  "Today's Revenue": ["आज की कमाई", "आजची कमाई"],
  "Tomorrow, 10 am-1 pm": ["कल, सुबह 10-दोपहर 1", "उद्या, सकाळी 10-दुपारी 1"],
  "Tomorrow, 4-7 pm": ["कल, शाम 4-7", "उद्या, संध्याकाळी 4-7"],
  "Tomorrow, 7-10 am": ["कल, सुबह 7-10", "उद्या, सकाळी 7-10"],
  "Total": ["कुल", "एकूण"],
  "Total quantity of products sold": ["कुल बिकी मात्रा", "एकूण विकलेले प्रमाण"],
  "Total stock": ["कुल स्टॉक", "एकूण साठा"],
  "Track order": ["ऑर्डर ट्रैक करें", "ऑर्डर ट्रॅक करा"],
  "Traditional mandi": ["पारंपरिक मंडी", "पारंपरिक बाजार समिती"],
  "Transport": ["ढुलाई", "वाहतूक"],
  "Transport to mandi": ["मंडी तक ढुलाई", "बाजार समितीपर्यंत वाहतूक"],
  "Type a message": ["संदेश लिखें", "संदेश लिहा"],
  "UPI": ["UPI", "UPI"],
  "Update stock": ["स्टॉक अपडेट करें", "साठा अपडेट करा"],
  "Use": ["लगाएँ", "वापरा"],
  "Using Farmlink": ["Farmlink से", "Farmlink वापरून"],
  "Value": ["कीमत", "मूल्य"],
  "Vegetable": ["सब्ज़ी", "भाजी"],
  "Vegetables": ["सब्ज़ियाँ", "भाज्या"],
  "View Inventory": ["स्टॉक देखें", "साठा पहा"],
  "Village / taluka": ["गाँव / तालुका", "गाव / तालुका"],
  "Visa, Mastercard, RuPay": ["Visa, Mastercard, RuPay", "Visa, Mastercard, RuPay"],
  "Week": ["हफ्ता", "आठवडा"],
  "What does delivery cost?": ["डिलीवरी का कितना खर्च है?", "डिलिव्हरीचा खर्च किती?"],
  "What is the MSP of wheat?": ["गेहूं का MSP क्या है?", "गव्हाचा MSP किती आहे?"],
  "Where is my order?": ["मेरा ऑर्डर कहाँ है?", "माझी ऑर्डर कुठे आहे?"],
  "Which vegetable?": ["कौन सी सब्ज़ी?", "कोणती भाजी?"],
  "Which vegetables are fresh today?": ["आज कौन सी सब्ज़ियाँ ताज़ी हैं?", "आज कोणत्या भाज्या ताज्या आहेत?"],
  "Yes, cancel": ["हाँ, रद्द करें", "हो, रद्द करा"],
  "Yes, it is available.": ["हाँ, उपलब्ध है।", "हो, उपलब्ध आहे."],
  "Yesterday": ["कल", "काल"],
  "You": ["आप", "तुम्ही"],
  "You can ask more for {crop}": ["{crop} का ज़्यादा दाम माँग सकते हैं", "{crop} साठी जास्त किंमत मागू शकता"],
  "You have not made any offers yet.": ["आपने अभी कोई ऑफर नहीं भेजा।", "तुम्ही अजून कोणतीही ऑफर दिली नाही."],
  "You offer": ["आपका ऑफर", "तुमची ऑफर"],
  "You offered": ["आपने ऑफर किया", "तुम्ही ऑफर केली"],
  "You receive": ["आपको मिलेगा", "तुम्हाला मिळेल"],
  "You receive after 2% fee": ["2% शुल्क के बाद आपको मिलेगा", "2% शुल्कानंतर तुम्हाला मिळेल"],
  "You save about {amount} compared with the local market.": [
    "स्थानीय बाज़ार से लगभग {amount} की बचत।",
    "स्थानिक बाजारापेक्षा सुमारे {amount} ची बचत."
  ],
  "You sell about {kg} a day; current stock lasts {days} days.": [
    "आप रोज़ लगभग {kg} बेचते हैं; मौजूदा स्टॉक {days} दिन चलेगा।",
    "तुम्ही रोज सुमारे {kg} विकता; सध्याचा साठा {days} दिवस पुरेल."
  ],
  "Your earnings (after 2% fee)": ["आपकी कमाई (2% शुल्क के बाद)", "तुमची कमाई (2% शुल्कानंतर)"],
  "Your inventory looks healthy": ["आपका स्टॉक ठीक है", "तुमचा साठा चांगला आहे"],
  "Your name": ["आपका नाम", "तुमचे नाव"],
  "Your price": ["आपका दाम", "तुमची किंमत"],
  "Your price is below the APMC rate of {price}/kg.": [
    "आपका दाम APMC भाव {price}/kg से कम है।",
    "तुमची किंमत APMC दर {price}/kg पेक्षा कमी आहे."
  ],
  "Your price per kg": ["प्रति kg आपका दाम", "प्रति kg तुमची किंमत"],
  "Your stock is empty.": ["आपका स्टॉक खाली है।", "तुमचा साठा रिकामा आहे."],
  "at": ["में", "ला"],
  "available": ["उपलब्ध", "उपलब्ध"],
  "below your price": ["आपके दाम से कम", "तुमच्या किमतीपेक्षा कमी"],
  "by": ["द्वारा", "कडून"],
  "days": ["दिन", "दिवस"],
  "e.g. Organic, no pesticides, sorted by size": [
    "जैसे: जैविक, बिना कीटनाशक, आकार के अनुसार छँटा",
    "उदा. सेंद्रिय, कीटकनाशक नाही, आकारानुसार निवडलेले"
  ],
  "from": ["से", "कडून"],
  "in stock": ["स्टॉक में", "साठ्यात"],
  "instead of": ["की जगह", "ऐवजी"],
  "less": ["कम", "कमी"],
  "listed at": ["दाम", "किंमत"],
  "listings": ["लिस्टिंग", "लिस्टिंग"],
  "max": ["अधिकतम", "कमाल"],
  "more profit": ["ज़्यादा मुनाफा", "जास्त नफा"],
  "or try the demo": ["या डेमो आज़माएँ", "किंवा डेमो वापरून पहा"],
  "products": ["माल", "माल"],
  "vs yesterday": ["कल की तुलना में", "कालच्या तुलनेत"],
  "wants": ["चाहते हैं", "हवे आहे"],
  "{crop} is priced high": ["{crop} का दाम ज़्यादा है", "{crop} ची किंमत जास्त आहे"],
  "{farmer} will confirm soon. Delivery: {slot}.": [
    "{farmer} जल्द पुष्टि करेंगे। डिलीवरी: {slot}।",
    "{farmer} लवकरच खात्री करतील. डिलिव्हरी: {slot}."
  ],
  "{n} offers waiting": ["{n} ऑफर बाकी", "{n} ऑफर प्रलंबित"],
  "{n} products, {live} visible to buyers": [
    "{n} माल, {live} खरीदारों को दिख रहे",
    "{n} माल, {live} खरेदीदारांना दिसत आहेत"
  ],
};
