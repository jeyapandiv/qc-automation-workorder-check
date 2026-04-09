(defun split-string (str delim / pos start out)
  ;; Utility: split a string by delimiter into a list
  ;; vl-string-search is 0-based, substr is 1-based
  (setq out '() start 0)
  (while (setq pos (vl-string-search delim str start))
    (setq out (cons (substr str (+ start 1) (- pos start)) out))
    (setq start (+ pos (strlen delim)))
  )
  ;; add last piece
  (setq out (cons (substr str (+ start 1)) out))
  (reverse out)
)

(defun remove-duplicates (lst / out)
  ;; Pure AutoLISP duplicate remover
  (setq out '())
  (foreach v lst
    (if (not (member v out))
      (setq out (cons v out))
    )
  )
  (reverse out)
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;Extract work orders from CSV;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun read-csv-workorders (filename / file line pos1 pos2 pos3 pos4 pos5 pos6 values)
  ;; Read CSV file and collect only 6th column values
  (setq values '())
  (setq file (open filename "r"))
  (if file
    (while (setq line (read-line file))
      ;; find 1st comma
      (setq pos1 (vl-string-search "," line))
      (if pos1
        (progn
          ;; find 2nd comma
          (setq pos2 (vl-string-search "," line (+ pos1 1)))
          (if pos2
            (progn
              ;; find 3rd comma
              (setq pos3 (vl-string-search "," line (+ pos2 1)))
              (if pos3
                (progn
                  ;; find 4th comma
                  (setq pos4 (vl-string-search "," line (+ pos3 1)))
                  (if pos4
                    (progn
                      ;; find 5th comma
                      (setq pos5 (vl-string-search "," line (+ pos4 1)))
                      (if pos5
                        (progn
                          ;; find 6th comma
                          (setq pos6 (vl-string-search "," line (+ pos5 1)))
                          (if pos6
                            ;; extract substring between 5th and 6th comma
                            (setq values (append values
                                                 (list (vl-string-trim " ,\""
                                                                       (substr line (+ pos5 2)
                                                                               (- pos6 pos5 1))))))
                          )
                        )
                      )
                    )
                  )
                )
              )
            )
          )
        )
      )
    )
    (prompt "\nError: Could not open CSV file.")
  )
  (if file (close file))
  ;; remove duplicates before returning
  (remove-duplicates values)
)

(defun get-prefixes (values / prefixes)
  ;; Collect unique 2-letter prefixes from work order list
  (setq prefixes '())
  (foreach v values
    (if (>= (strlen v) 2)
      (setq prefixes (cons (substr v 1 2) prefixes))
    )
  )
  (remove-duplicates (reverse prefixes))
)

(defun filter-by-prefix (values prefix / out pfx)
  ;; Keep only values that start with chosen prefix
  (setq out '()
        pfx (strcase prefix))
  (foreach v values
    (if (and (>= (strlen v) (strlen pfx))
             (= (strcase (substr v 1 (strlen pfx))) pfx))
      (setq out (cons v out))
    )
  )
  (reverse out)
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;Collect marked work orders;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun collect-block-attribute-values (targetAttributeName / ss i ent att val blockValues)
  ;; Collect unique attribute values from blocks inside user selection
  (setq blockValues '())
  (prompt "\nSelect blocks (drag a window or click): ")
  (setq ss (ssget '((0 . "INSERT"))))
  (if ss
    (progn
      (setq i 0)
      (while (< i (sslength ss))
        (setq ent (ssname ss i))
        (setq att (entnext ent))
        (while att
          (if (= (cdr (assoc 0 (entget att))) "ATTRIB")
            (if (= (strcase (cdr (assoc 2 (entget att)))) (strcase targetAttributeName))
              (progn
                (setq val (cdr (assoc 1 (entget att))))
                ;; Strip suffix after "."
                (if (vl-string-search "." val)
                  (setq val (substr val 1 (vl-string-search "." val)))
                )
                ;; Print value to command line
                (prompt (strcat "\nFound attribute value: " val))
                ;; trim spaces
                (setq val (vl-string-trim " ,\"" val))
                ;; keep everything except blanks and XXXXX
                (if (and (/= val "")
                         (not (wcmatch (strcase val) "*XXXXX*")))
                  (setq blockValues (cons val blockValues))
                )
              )
            )
          )
          (setq att (entnext att))
        )
        (setq i (1+ i))
      )
    )
  )
  ;; Remove duplicates
  (setq blockValues (remove-duplicates (reverse blockValues)))
  blockValues
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;Compare work orders;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun compare-csv-and-blocks (csvValues blockValues / matched missing)
  ;; Compare CSV values against block attribute values
  (setq matched '())
  (setq missing '())
  (foreach v csvValues
    (if (member v blockValues)
      (setq matched (cons v matched))
      (setq missing (cons v missing))
    )
  )
  (list (reverse matched) (reverse missing))
)


;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;Write results to TXT file with counts;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun write-results-to-txt (matched missing / fullpath file)
  ;; Prompt user for full path and filename, then write results
  (setq fullpath (getfiled "Save Results As" "" "txt" 1))
  (if fullpath
    (progn
      (setq file (open fullpath "w"))

      (write-line "Matched Work Orders:" file)
      (foreach m matched (write-line m file))

      (write-line "" file)
      (write-line "Missing Work Orders:" file)
      (foreach n missing (write-line n file))

      ;; Add counts
      (write-line "" file)
      (write-line (strcat "Matched count: " (itoa (length matched))) file)
      (write-line (strcat "Missing count: " (itoa (length missing))) file)

      (close file)
      (prompt (strcat "\nResults saved to: " fullpath))
    )
  )
)

(defun c:VerifyWOA (/ filepath csvValues prefixes chosenPrefix filteredValues targetAttributeName blockValues result matched missing)
  ;; Main command function with dynamic series filtering
  (setq filepath (getfiled "Select CSV File" "" "csv" 0))
  (if filepath
    (progn
      ;; Step 1: Read CSV
      (setq csvValues (read-csv-workorders filepath))

      ;; Step 2: Collect unique series prefixes from CSV
      (setq prefixes (get-prefixes csvValues))
      (prompt "\nAvailable work order series extracted from CSV:")
      (foreach p prefixes (prompt (strcat " " p)))

      ;; Step 3: Ask user to type one of the series shown
      (setq chosenPrefix (getstring "\nType the series prefix you want to check: "))

      ;; Step 4: Filter CSV values by chosen prefix
      (setq filteredValues (filter-by-prefix csvValues chosenPrefix))

      ;; Debug: print filtered values
      (prompt "\n--- Filtered CSV Work Orders ---")
      (foreach v filteredValues
        (prompt (strcat "\n" v))
      )
      (prompt (strcat "\nTotal filtered CSV values: " (itoa (length filteredValues))))
      (prompt "\n--- End of Filtered Work Orders ---")

      ;; Step 5: Ask user to choose attribute name
      (initget "AREAPREFIX MLDG#")
      (setq targetAttributeName (getkword "\nSelect attribute name [AREAPREFIX/MLDG#]: "))

      ;; Step 6: Collect block attribute values
      (setq blockValues (collect-block-attribute-values targetAttributeName))

      ;; Step 7: Compare CSV vs Blocks
      (setq result (compare-csv-and-blocks filteredValues blockValues))
      (setq matched (car result))
      (setq missing (cadr result))

      ;; Step 8: Write results to TXT (with counts)
      (write-results-to-txt matched missing)

      ;; Extra summary in command line
      (prompt (strcat "\nMatched count: " (itoa (length matched)) ", Missing count: " (itoa (length missing))))
    )
  )
  (princ)
)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
;;;;;;Jump to layout from elevation tag;;;;;;;;;
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(defun elev-last-index-of (str token / idx start found)
  ;; Return last index of token in str (0-based), or nil if not found
  (setq start 0
        found nil)
  (while (setq idx (vl-string-search token str start))
    (setq found idx
          start (1+ idx))
  )
  found
)

(defun elev-extract-page-token (s / idx)
  ;; Return text after last '.' if present, else original text
  (setq idx (elev-last-index-of s "."))
  (if idx
    (substr s (+ idx 2))
    s
  )
)

(defun elev-find-layout-match (candidate / layouts upcand match)
  ;; Find best matching layout by name
  (setq layouts (layoutlist)
        upcand (strcase candidate)
        match nil)

  ;; 1) Exact match
  (foreach lay layouts
    (if (= (strcase lay) upcand)
      (setq match lay)
    )
  )

  ;; 2) Ends with ".<candidate>";;
  (if (not match)
    (foreach lay layouts
      (if (wcmatch (strcase lay) (strcat "*." upcand))
        (setq match lay)
      )
    )
  )

  ;; 3) Contains candidate anywhere ;;
  (if (not match)
    (foreach lay layouts
      (if (wcmatch (strcase lay) (strcat "*" upcand "*"))
        (setq match lay)
      )
    )
  )

  match
)

(defun c:GoToElevTagLayout (/ sel ent ed att etype sheetRefVals tagName sheetRefTags attVal
                              bottomVal pageToken match v)
  ;; Click elevation tag block and jump to matching layout tab
  (prompt "\nSelect one elevation tag block: ")
  (setq sel (entsel))

  (if (and sel (setq ent (car sel)))
    (progn
      (setq ed (entget ent))
      (if (= (cdr (assoc 0 ed)) "INSERT")
        (progn
          (setq sheetRefVals '()
                sheetRefTags '("SHEET_REFERENCE_EAST" "SHEET_REFERENCE_WEST" "SHEET_REFERENCE_NORTH" "SHEET_REFERENCE_SOUTH")
                att (entnext ent))

          ;; Collect attributes belonging to this INSERT only (stop at SEQEND)
          (while att
            (setq ed (entget att))
            (setq etype (cdr (assoc 0 ed)))
            (if (= etype "SEQEND")
              (setq att nil)
              (progn
                (if (= etype "ATTRIB")
                  (progn
                    (setq tagName (strcase (cdr (assoc 2 ed))))
                    (setq attVal (vl-string-trim " ,\"" (cdr (assoc 1 ed))))
                    (if (/= attVal "")
                      ;; Use only explicit sheet-reference tags
                      (if (member tagName sheetRefTags)
                        (setq sheetRefVals (cons attVal sheetRefVals))
                      )
                    )
                  )
                )
                (if att (setq att (entnext att)))
              )
            )
          )

          ;; Use only SHEET_REFERENCE_* values to resolve layout
          (setq bottomVal nil)
          (foreach v sheetRefVals
            (if (and (not bottomVal) (elev-find-layout-match v))
              (setq bottomVal v)
            )
          )

          ;; If no direct match found, use first available SHEET_REFERENCE_* value
          (if (not bottomVal)
            (foreach v sheetRefVals
              (if (not bottomVal)
                (setq bottomVal v)
              )
            )
          )

          (if bottomVal
            (progn
              (setq pageToken (elev-extract-page-token bottomVal))

              ;; Try layout matching using full bottom text first, then token after last dot
              (setq match (elev-find-layout-match bottomVal))
              (if (and (not match) (/= pageToken ""))
                (setq match (elev-find-layout-match pageToken))
              )

              (if match
                (progn
                  (setvar "CTAB" match)
                  (prompt (strcat "\nTag page text: " bottomVal
                                  " | Switched to layout: " match))
                )
                (prompt (strcat "\nNo matching layout found for: " bottomVal
                                " (page token: " pageToken ")"))
              )
            )
            (prompt "\nSelected block does not contain SHEET_REFERENCE_EAST/WEST/NORT/SOUTH values.")
          )
        )
        (prompt "\nSelected object is not a block reference.")
      )
    )
    (prompt "\nNothing selected.")
  )
  (princ)
)
