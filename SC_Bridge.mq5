//+-----------------------------------------------------------------+
//|                                                    SC_Bridge.mq5 |
//|                                  Copyright 2026, MetaQuotes Ltd. |
//|                                             https://www.mql5.com |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+

// 2 prices because sometimes tick doesnt work because it never instantiates
// the second price is the fallback 1st is current tick
MqlTick priceInfo[2];

struct SSetupParams {
   int m_id;
   string m_symbol;
   double m_priceSL;
   double m_priceTP;
   double m_priceENTRY;
   double m_priceSAFE_ENTRY;
   double m_priceTRIG;
   int m_mode;
   long m_date;

   void SSetupParams(void) {};
   void SSetupParams(string symbol, double sl, double tp, double entry, int id,
                     int mode, double trig, double sEntry, long date)
       : m_symbol(symbol), m_priceSL(sl), m_priceENTRY(entry), m_id(id),
         m_mode(mode), m_priceTRIG(trig), m_priceSAFE_ENTRY(sEntry),
         m_date(date) {};
};

class CDb {
   int m_db;
   string m_dbName;

 public:
   void CDb() {
      m_dbName = "DB_sc-bridge.sqlite";
      m_db = DatabaseOpen(m_dbName, DATABASE_OPEN_READWRITE);
      if (m_db == INVALID_HANDLE) {
         Alert("DB: ", m_dbName, " open failed with code ", GetLastError());
         ResetLastError();
      } else {
         Print("db connection successful");
      }
   };
   void CDb(string name) : m_dbName(name) {};
   int id() { return (m_db); };
   ~CDb() { DatabaseClose(m_db); }
};

CDb DB;

class CSetup {
   SSetupParams m_params;
   //^^each instance of CSetup has its own params set by DatabaseReadBind
   int m_request;

 public:
   void CSetup() {};
   void latest() {
      m_request = DatabasePrepare(DB.id(), "SELECT * from SC_ORDERS LIMIT 1");
      // loop just for reference: the loop terminates when the thing becomes 0,
      //  this info might be useful later. TODO: change to while loop
      DatabaseReadBind(m_request, m_params);
      Print("ID", ": ", m_params.m_id);
      Print("SYMBOL", ": ", m_params.m_symbol);
      Print("SL", ": ", m_params.m_priceSL);
      Print("TP", ": ", m_params.m_priceTP);
      Print("ENTRY", ": ", m_params.m_priceENTRY);
      Print("!ENTRY", ": ", m_params.m_priceSAFE_ENTRY);
      Print("TRIG", ": ", m_params.m_priceTRIG);
      Print("DATE", ": ", m_params.m_date);

      DatabaseFinalize(m_request);
      if (GetLastError() == 5126) {
         ResetLastError();
         // this is just an error to say DatabaseReadBind cant find anymore
         // stuff
      }
   };
   void listAll() {
      m_request = DatabasePrepare(DB.id(), "SELECT * from TEST_ORDERS");
      // loop just for reference: the loop terminates when the thing becomes 0,
      //  this info might be useful later. TODO: change to while loop
      for (int i = 0; DatabaseReadBind(m_request, m_params); i++) {
         Print("ID", ": ", m_params.m_id);
         Print("SYMBOL", ": ", m_params.m_priceSL);
         Print("SL", ": ", m_params.m_priceSL);
         Print("TP", ": ", m_params.m_priceTP);
         Print("ENTRY", ": ", m_params.m_priceENTRY);
         Print("!ENTRY", ": ", m_params.m_priceSAFE_ENTRY);
         Print("TRIG", ": ", m_params.m_priceTRIG);
         Print("DATE", ": ", m_params.m_date);
      };
      DatabaseFinalize(m_request);
      if (GetLastError() == 5126) {
         ResetLastError();
         // this is just an error to say DatabaseReadBind cant find anymore
         // stuff
      }
   };
   void draw() {
      SSetupParams p = m_params;
      CHline *hlines[4];
      string lineNames[] = {"SL", "TRIG", "ENTRY", "TP"};
      // double prices[] = {3554.00, 3568.90, p.m_priceENTRY, p.m_priceTP};
      double prices[] = {p.m_priceSL, p.m_priceTRIG, p.m_priceENTRY,
                         p.m_priceTP};
      for (int i = 0; i < ArraySize(hlines); i++) {
         ResetLastError();
         hlines[i] = new CHline();
         hlines[i].init(lineNames[i], prices[i], clrDeepPink, STYLE_SOLID);

         hlines[i].draw();
         delete hlines[i];
         Print(GetLastError());
      };
   };
   SSetupParams params() { return m_params; };
};

class CSetups {
   CSetup *m_setups[2];

 public:
   void CSetups() { m_setups[0] = new CSetup(); };
   void getLatest() {
      m_setups[0].latest();
      m_setups[0].draw();
   };
   ~CSetups() {
      for (int i = 0; i < ArraySize(m_setups); i++) {
         // If you use create an object using "new" you have to delete it
         delete m_setups[i];
      };
   };
};

class CShape {
 protected:
 public:
   long m_chartId;
   string m_name;
   void CShape(void) { m_chartId = ChartID(); };
   void CShape(string name) {};
   void CShape(string name, int id) : m_name(name), m_chartId(id) {};
   long test() { return m_chartId; }
};

class CBtn : CShape {
   int m_sizeX;
   int m_sizeY;
   ENUM_BASE_CORNER m_corner;
   int m_distanceX;
   int m_distanceY;
   string m_text;
   int m_fontSize;
   string m_font;
   color m_colourBG;

 public:
   void CBtn() {};

   void CBtn(string name, ENUM_BASE_CORNER corner, int distX, int distY,
             string text)
       : CShape(name, ChartID()), m_distanceX(distX), m_distanceY(distY),
         m_text(text), m_corner(corner) {
      m_sizeX = 90;
      m_sizeY = 30;
      m_fontSize = 8;
      m_font = "Lucidia Console";
   };

   void init(string name, ENUM_BASE_CORNER corner, int distX, int distY) {

      m_sizeX = 110;
      m_sizeY = 30;
      m_fontSize = 8;
      m_font = "Lucidia Console";
      m_name = name;
      m_corner = corner;
      m_distanceY = distY;
      m_distanceX = distX;
      m_text = name;
   }
   void draw() {
      ObjectCreate(m_chartId, m_name, OBJ_BUTTON, 0, 0, 0);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_XSIZE, m_sizeX);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_YSIZE, m_sizeY);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_CORNER, m_corner);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_YDISTANCE, m_distanceY);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_XDISTANCE, m_distanceX);
      ObjectSetString(m_chartId, m_name, OBJPROP_TEXT, m_text);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_FONTSIZE, m_fontSize);
      ObjectSetString(m_chartId, m_name, OBJPROP_FONT, m_font);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_COLOR, clrYellow);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_BGCOLOR, clrCadetBlue);
      ChartRedraw();
   };

   virtual void clicked() { // virtual so that it can be changed by inherited
      ObjectSetInteger(m_chartId, m_name, OBJPROP_BGCOLOR, clrThistle);
      ChartRedraw();
   };

   void reset() {
      ObjectSetInteger(m_chartId, m_name, OBJPROP_STATE, 0);
      ObjectSetInteger(m_chartId, m_name, OBJPROP_BGCOLOR, clrCadetBlue);
      ChartRedraw();
   };

   string getName() { return m_name; }
};

class CHline : CShape {
   string m_lineName;
   double m_price;
   color m_clr;
   ENUM_LINE_STYLE m_style;

 public:
   void CHline() {};
   void init(string name, int p, color clr, ENUM_LINE_STYLE style) {
      m_lineName = name;
      m_price = p;
      m_clr = clr;
      m_style = style;
   };
   void draw() {
      ObjectCreate(ChartID(), m_lineName, OBJ_HLINE, 0, 0, m_price);
      ObjectSetInteger(ChartID(), m_lineName, OBJPROP_COLOR, m_clr);
      ObjectSetInteger(ChartID(), m_lineName, OBJPROP_HIDDEN, false);
      ObjectSetInteger(ChartID(), m_lineName, OBJPROP_WIDTH, 3);
      ObjectSetInteger(ChartID(), m_lineName, OBJPROP_SELECTABLE, true);
      ObjectSetInteger(ChartID(), m_lineName, OBJPROP_BACK, true);

      ChartRedraw();
   };
};

class CPullBtn : public CBtn {
 public:
   void clicked() override {
      CBtn::clicked(); // this calls the inherited classes original method
      setups.getLatest();
   }
};

class CTogBtn : public CBtn {
   bool m_toggleState;

 public:
   void clicked() override {
      CBtn::clicked();
      if (m_toggleState == 0) {
         ObjectsDeleteAll(ChartID(), -1, OBJ_HLINE);
         m_toggleState = 1;
      } else {
         m_toggleState = 0;
         setups.getLatest();
      }

      // setups.getLatest();
      //  Print("hey from tog");
   }
};

class CGui {
 private:
   CBtn *m_btns[2];

 public:
   void CGui() {
      string btnNames[] = {"PULL LATEST", "TOGGLE SETUP"};
      int xVal = 10;

      m_btns[0] = new CPullBtn();
      m_btns[0].init(btnNames[0], CORNER_LEFT_LOWER, xVal, 40);
      m_btns[0].draw();

      m_btns[1] = new CTogBtn();
      m_btns[1].init(btnNames[1], CORNER_LEFT_LOWER, xVal, 80);
      m_btns[1].draw();
   };
   void clickButton(string name) {
      for (int i = 0; i < ArraySize(m_btns); i++) {
         if (name == m_btns[i].getName()) {
            m_btns[i].clicked();
         };
      };
   };
   void resetAllButtons() {
      for (int i = 0; i < ArraySize(m_btns); i++) {
         m_btns[i].reset();
      };
   };
   ~CGui() {
      for (int i = 0; i < ArraySize(m_btns); i++) {
         // If you use create an object using "new" you have to delete it
         delete m_btns[i];
      };
   };
};

CGui gui; // Global GUI Variable
CSetups setups;

int OnInit() {
   EventSetTimer(2); // create Timer
   // setup db
   Comment("i love my bbc(big booty caucasian)");
   return (INIT_SUCCEEDED);
}
//+------------------------------------------------------------------+
//| Expert deinitialization function                                 |
//+------------------------------------------------------------------+
void OnDeinit(const int reason) {
   //--- destroy timer
   EventKillTimer();
}
//+------------------------------------------------------------------+
//| Expert tick function                                             |
//+------------------------------------------------------------------+
void OnTick() {
   //---
   SymbolInfoTick(ChartSymbol(), priceInfo[0]);
}
//+------------------------------------------------------------------+
//| Timer function                                                   |
//+------------------------------------------------------------------+
void OnTimer() {
   // SymbolInfoTick(ChartSymbol(), priceInfo[1]);
   // ArrayPrint(priceInfo);

   gui.resetAllButtons();

   datetime t1 = iTime(NULL, 0, 0);
   datetime t2 = iTime(NULL, 0, 20);
   double p1 = iClose(NULL, 0, 0);
   double p2 = iClose(NULL, 0, 20);
}
//+------------------------------------------------------------------+
//| Trade function                                                   |
//+------------------------------------------------------------------+
void OnTrade() {
   //---
}
//+------------------------------------------------------------------+
//| TradeTransaction function                                        |
//+------------------------------------------------------------------+
void OnTradeTransaction(const MqlTradeTransaction &trans,
                        const MqlTradeRequest &request,
                        const MqlTradeResult &result) {
   //---
}
//+------------------------------------------------------------------+
//| ChartEvent function                                              |
//+------------------------------------------------------------------+
void OnChartEvent(const int32_t id, const long &lparam, const double &dparam,
                  const string &sparam) {

   if (id == CHARTEVENT_OBJECT_CLICK) {
      gui.clickButton(sparam);
   };
   //---
}
//+------------------------------------------------------------------+
