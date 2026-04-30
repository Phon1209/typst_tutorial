
#let project(body) = {
  // --- การตั้งค่าหน้ากระดาษ ---
  set page(
    paper: "a4",
    margin: (left: 30mm, right: 20mm, top: 30mm, bottom: 25mm),
    header: [
      #grid(
        columns: (1fr, 1fr),
        [_วิชาคณิตศาสตร์_],
        align(right, context[$#counter(page).display()$])
      )
      #v(-0.8em)
      #line(length: 100%, stroke: 0.25pt + black)
    ]
  )

  // --- การตั้งค่าตัวอักษร ---
  set text(font: "TH Sarabun New", size: 17pt, lang: "th")
  set par(justify: true)
  
  // --- การจัดการหัวข้อ (Heading) ---
// การตั้งค่าเลขหัวข้อแบบเงื่อนไข
set heading(numbering: (..nums) => {
  let values = nums.pos()
  if values.len() == 1 {
    // ถ้าเป็น Heading ระดับ 1 ให้แสดงแบบมีจุด (เช่น 1.)
    numbering("1.", ..values)
  } else {
    // ถ้าเป็นระดับย่อย (1.1, 1.1.1) ให้แสดงแบบไม่มีจุดปิดท้าย
    numbering("1.1.", ..values)
  }
})
  
show heading.where(level: 1): it => {
    counter(math.equation).update(0)
    counter("definition").update(0) // รีเซตตัวนับบทนิยาม
    counter("theorem").update(0)    // รีเซตตัวนับทฤษฎีบท
    counter("problem").update(0)    // รีเซตตัวนับโจทย์
    it
  }
  

  // --- การจัดการคณิตศาสตร์ ---
  show math.equation: set text(font: "Latin Modern Math", size: 12pt)
  
  // ตั้งค่าเลขสมการรันตามบทและเป็น Math Mode
  set math.equation(numbering: n => {
    context {
      let h1 = counter(heading).get().at(0)
      $#numbering("(1.1)", h1, n)$
    }
  })

  // --- การจัดการการอ้างอิง (@label) ---
  show ref: it => {
    let el = it.element
    if el != none and el.func() == math.equation {
      link(it.target, context {
        let h1 = counter(heading).at(el.location()).at(0)
        let eq_num = counter(math.equation).at(el.location()).at(0)
        $#numbering("(1.1)", h1, eq_num) $
      })
    } else {
      it
    }
  }

  body // ส่วนนี้สำคัญมาก คือการนำเนื้อหาจาก main.typ มาวาง
}

// ==========================================
// ส่วนของตัวนับและฟังก์ชัน Helper
// ==========================================

#let def-counter  = counter("definition")
#let thm-counter  = counter("theorem")
#let prob-counter = counter("problem")

// ปรับปรุง get-number ให้ดึงค่าบทเรียนปัจจุบัน ณ ตำแหน่งที่ใช้งาน
#let get-number(c) = context {
  let ch = counter(heading).get().first()
  let num = c.get().first()
  // ใช้ฟอนต์ Math Mode เพื่อความสวยงาม (ถ้าชอบแบบปกติให้ลบ $ $ ออกได้ครับ)
  $ #numbering("1.1", ch, num) $
}


// ==========================================
// 1. การตั้งค่าสีและตัวแปรส่วนกลาง (Global Settings)
// ==========================================

// กำหนดรหัสสีหลักที่ใช้ในเอกสาร
#let color-definition = rgb("#3daee9") // สีฟ้า (บทนิยาม)
#let color-theorem    = rgb("#e67e22") // สีส้ม (ทฤษฎีบท)
#let color-problem    = rgb("#27ae60") // สีเขียว (โจทย์ฝึกหัด)
#let color-solution   = rgb("#bdc3c7") // สีเทา (วิธีทำ/บทพิสูจน์)

// ตัวนับเลข (Counters) สำหรับแต่ละประเภทเนื้อหา
#let def-counter  = counter("definition")
#let thm-counter  = counter("theorem")
#let prob-counter = counter("problem")

// ฟังก์ชันสำหรับดึงเลขลำดับในรูปแบบ "บทที่.ลำดับ" (เช่น 1.2)
#let get-number(c) = context {
  let ch = counter(heading).get().first()
  let num = c.get().first()
  str(ch) + "." + str(num)
}

// ==========================================
// 2. ฟังก์ชันหลักสำหรับสร้างกล่อง (Core Box Function)
// ==========================================

/// ฟังก์ชันสร้างกล่องข้อความอเนกประสงค์
/// - title: ชื่อหัวข้อ (String)
/// - c: ตัวนับที่ต้องการใช้ (Counter หรือ none)
/// - color: สีหลักของกล่อง (Color)
/// - icon: สัญลักษณ์ที่มุมขวาล่าง (String/Symbol)
/// - body: เนื้อหาภายในกล่อง
#let elegant-box(title: "", c: none, color: blue, icon: "", body) = {
  // เพิ่มเลขลำดับถ้ามีการระบุตัวนับมาให้
  if c != none { c.step() }
  let label-text = title + if c != none { " " + get-number(c) } else { "" }

  block(
    width: 100%,
    fill: color.lighten(96%), // พื้นหลังสีจางมากเพื่อให้ตัวอักษรอ่านง่าย
    stroke: 0.8pt + color,    // เส้นขอบตามสีหลัก
    radius: 6pt,              // ความโค้งของมุมกล่อง
    inset: (top: 20pt, left: 15pt, right: 15pt, bottom: 15pt),
    above: 2.5em,             // ระยะห่างจากเนื้อหาด้านบน
    below: 1.5em,             // ระยะห่างจากเนื้อหาด้านล่าง
    [
      // ส่วนของป้ายหัวข้อ (Label) ที่ยื่นออกมา
      #place(
        top + left,
        dy: -32pt, dx: -5pt,
        rect(
          fill: color,
          radius: 4pt,
          inset: (x: 10pt, y: 6pt),
          text(fill: white, weight: "bold", size: 1.1em, label-text)
        )
      )
      
      // เนื้อหาภายในกล่อง
      #text(body)
      
      // ไอคอนสัญลักษณ์ที่มุมขวาล่าง
      #if icon != "" {
        place(bottom + right, dx:10pt, dy: 10pt, text(fill: color.lighten(10%), size: 1em, icon))
      }
    ]
  )
}

// ==========================================
// 3. ฟังก์ชันเรียกใช้งานเฉพาะทาง (Specific Components)
// ==========================================

// --- กลุ่มที่มีการรันตัวเลข ---

/// กล่องบทนิยาม (สีฟ้า)
#let definition(body) = elegant-box(
  title: "บทนิยาม", 
  c: def-counter, 
  color: color-definition, 
  icon: "♣", 
  body
)

/// กล่องทฤษฎีบท (สีส้ม)
#let theorem(title: "ทฤษฎีบท", body) = elegant-box(
  title: title, 
  c: thm-counter, 
  color: color-theorem, 
  icon: "♥", 
  body
)

/// กล่องโจทย์ฝึกหัด (สีเขียว)
#let problem(body) = elegant-box(
  title: "ฝึกโจทย์", 
  c: prob-counter, 
  color: color-problem, 
  icon: "✐", 
  body
)

// --- กลุ่มที่ไม่มีการรันตัวเลข (ใช้สำหรับอธิบายเพิ่มเติม) ---

/// กล่องวิธีทำ (สีเทา)
#let solution(body) = elegant-box(
  title: text(fill: black, [วิธีทำ]), 
  c: none, 
  color: color-solution, 
  icon: "", 
  body
)

/// กล่องบทพิสูจน์ (สีเทา)
#let proof(body) = elegant-box(
  title: text(fill: black, [บทพิสูจน์]), 
  c: none, 
  color: color-solution, 
  icon: none, 
  body
)

// ==========================================
// 4. ฟังก์ชันจัดการตัวเลือก (Choice System)
// ==========================================

/// ฟังก์ชันสร้างตัวเลือก (กขค) สำหรับโจทย์ปรนัย
/// - items: รายการตัวเลือก (Array)
#let choices(items) = {
  grid(
    columns: (1fr, 1fr), // แบ่งเป็น 2 คอลัมน์เท่าๆ กัน
    column-gutter: 2em,  // ระยะห่างระหว่างคอลัมน์
    row-gutter: 1.2em,   // ระยะห่างระหว่างแถว
    ..items.enumerate().map(((i, item)) => {
      [#text(weight: "bold")[$#((i + 1)))$] #h(0.5em) #item]
    })
  )
}
