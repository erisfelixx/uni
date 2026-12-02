-- Однозв'язний лінійниц список (інформаційне поле типу Integer)nз додаванням і видаленням вузлів
-- Після редагування запитується N, і список розбивається на два:
--   перший  — вузли зі значенням > N,
--   другий  — решта вузлів (значення <= N)




module Main (main) where

import System.IO
import Text.Read (readMaybe)

data List = Nil | Node Integer List

instance Show List where
  show Nil           = "Nil"
  show (Node v next) = show v ++ " -> " ++ show next


-- = = = = = =
-- Операції над списком (чисті рекурсивні функції)



-- | Додати вузол на початок списку
pushFront :: Integer -> List -> List
pushFront x lst = Node x lst

-- | Додати вузол у кінець списку
pushBack :: Integer -> List -> List
pushBack x Nil           = Node x Nil
pushBack x (Node v next) = Node v (pushBack x next)

-- | Вставити вузол на позицію p (нумерація з 1!!)
insertAt :: Int -> Integer -> List -> List
insertAt p x lst | p <= 1 = Node x lst
insertAt _ x Nil           = Node x Nil
insertAt p x (Node v next) = Node v (insertAt (p - 1) x next)

-- | Видалити перший вузол із заданим значенням
deleteValue :: Integer -> List -> (List, Bool)
deleteValue _ Nil = (Nil, False)
deleteValue x (Node v next)
  | v == x    = (next, True)
  | otherwise = let (rest, found) = deleteValue x next
                in (Node v rest, found)

-- | Видалити вузол на позиції p
deleteAt :: Int -> List -> (List, Bool)
deleteAt _ Nil            = (Nil, False)
deleteAt 1 (Node _ next)  = (next, True)
deleteAt p (Node v next)
  | p < 1     = (Node v next, False)
  | otherwise = let (rest, ok) = deleteAt (p - 1) next
                in (Node v rest, ok)

-- | Кількість вузлів у списку
listLength :: List -> Int
listLength Nil           = 0
listLength (Node _ next) = 1 + listLength next

-- | Розбиття списку за числом n за один прохід: вузол зі значенням > n потрапляє в перший список, інакше — у другий
splitByN :: Integer -> List -> (List, List)
splitByN _ Nil = (Nil, Nil)
splitByN n (Node v next)
  | v > n     = (Node v greater, rest)
  | otherwise = (greater, Node v rest)
  where
    (greater, rest) = splitByN n next



-- = = = = = =
-- Введення з клавіатури

prompt :: String -> IO String
prompt msg = putStr msg >> hFlush stdout >> getLine

-- | Зчитування цілого числа з повторним запитом при помилці
askInteger :: String -> IO Integer
askInteger msg = do
  s <- prompt msg
  case readMaybe s of
    Just x  -> return x
    Nothing -> putStrLn " Введіть ціле число" >> askInteger msg

-- | Зчитування позиції
askPosition :: String -> IO Int
askPosition msg = do
  s <- prompt msg
  case readMaybe s of
    Just p | p >= 1 -> return p
    _ -> putStrLn " Введіть номер позиції (1, 2, ...)" >> askPosition msg





-- | Цикл редагування (повертає список після завершення редагування)
editLoop :: List -> IO List
editLoop lst = do
  putStrLn ""
  putStrLn ("Список: " ++ show lst ++ "   (вузлів: " ++ show (listLength lst) ++ ")")
  putStrLn "1. Додати вузол на початок"
  putStrLn "2. Додати вузол у кінець"
  putStrLn "3. Вставити вузол на позицію"
  putStrLn "4. Видалити вузол за значенням"
  putStrLn "5. Видалити вузол за позицією"
  putStrLn "0. Завершити редагування"
  choice <- prompt "> "
  case words choice of
    ["1"] -> do
      x <- askInteger "Значення: "
      editLoop (pushFront x lst)
    ["2"] -> do
      x <- askInteger "Значення: "
      editLoop (pushBack x lst)
    ["3"] -> do
      p <- askPosition "Позиція: "
      x <- askInteger "Значення: "
      editLoop (insertAt p x lst)
    ["4"] -> do
      x <- askInteger "Значення для видалення: "
      let (lst', found) = deleteValue x lst
      if found then putStrLn "  Вузол видалено" else putStrLn "  Вузла з таким значенням немає"
      editLoop lst'
    ["5"] -> do
      p <- askPosition "Позиція для видалення: "
      let (lst', ok) = deleteAt p lst
      if ok then putStrLn "  Вузол видалено" else putStrLn "  Немає вузла на цій позиції"
      editLoop lst'
    ["0"] -> return lst
    _ -> putStrLn " Невірний пункт меню" >> editLoop lst

main :: IO ()
main = do
  hSetEncoding stdout utf8
  hSetEncoding stdin utf8
  hSetBuffering stdout NoBuffering
  putStrLn "=== Однозв'язний лінійний список ==="
  lst <- editLoop Nil
  putStrLn ("\nПідсумковий список: " ++ show lst)
  n <- askInteger "Введіть число N: "
  let (greater, rest) = splitByN n lst
  putStrLn ("Перший список (значення > " ++ show n ++ "):  " ++ show greater)
  putStrLn ("Другий список (значення <= " ++ show n ++ "): " ++ show rest)
