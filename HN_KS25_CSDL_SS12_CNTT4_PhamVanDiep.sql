create database QLThuVien;
use QLThuVien;

CREATE TABLE Category (
    CategoryID VARCHAR(5) PRIMARY KEY,
    CategoryName VARCHAR(50) NOT NULL
);

INSERT INTO Category (CategoryID, CategoryName) VALUES
('C0001', 'Science'),
('C0002', 'Literature'),
('C0003', 'Technology');

CREATE TABLE Book (
    BookID VARCHAR(6) PRIMARY KEY,
    Title VARCHAR(100) NOT NULL,
    Author VARCHAR(50),
    PublishYear INT,
    CategoryID VARCHAR(5),
    FOREIGN KEY (CategoryID) REFERENCES Category(CategoryID)
);

INSERT INTO Book (BookID, Title, Author, PublishYear, CategoryID) VALUES
('B00001', 'Physics Basic', 'John Smith', 2020, 'C0001'),
('B00002', 'SQL Master', 'David Lee', 2021, 'C0003'),
('B00003', 'Romeo & Juliet', 'Shakespeare', 2018, 'C0002'),
('B00004', 'Advanced Chemistry', 'Alice Brown', 2022, 'C0001'),
('B00005', 'Modern Web Dev', 'Kevin White', 2020, 'C0003');


CREATE TABLE Reader (
    ReaderID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    Phone VARCHAR(15)
);

INSERT INTO Reader (ReaderID, FullName, Gender, Phone) VALUES
('R00001', 'Nguyen Van A', 'Male', '0987654321'),
('R00002', 'Tran Thi B', 'Female', '0912345678'),
('R00003', 'Le Van C', 'Male', '0978123456');


CREATE TABLE Borrow (
    ReaderID VARCHAR(6),
    BookID VARCHAR(6),
    BorrowDate DATE,
    ReturnDate DATE,
    FineAmount DECIMAL(8,2),
    PRIMARY KEY (ReaderID, BookID),
    FOREIGN KEY (ReaderID) REFERENCES Reader(ReaderID),
    FOREIGN KEY (BookID) REFERENCES Book(BookID)
);

INSERT INTO Borrow (ReaderID, BookID, BorrowDate, ReturnDate, FineAmount) VALUES
('R00001', 'B00001', '2025-05-01', '2025-05-10', 100000),
('R00002', 'B00002', '2025-05-03', '2025-05-12', 0),
('R00001', 'B00004', '2025-05-05', '2025-05-15', 200000),
('R00003', 'B00003', '2025-05-02', '2025-05-09', 0);

-- Câu 1
create view ViewBookBasic as
select b.BookID, b.Title, c.CategoryName from Book b
join Category c on c.CategoryID = b.CategoryID;

-- Câu 2
create index idxTitle on Book(Title);

-- Câu 3
delimiter //

create procedure GetScienceBooks()
begin 
	select b.Title, c.CategoryName from Book b
    join Category c on c.CategoryID = b.CategoryID
    where c.CategoryName = 'Science';
end //

delimiter ;

call GetScienceBooks();

-- Câu 4
-- a
create view ViewBookCountByCategory as
select c.CategoryName, count(b.BookID) as TotalBooks from Category c
join Book b on b.CategoryID = c.CategoryID
group by c.CategoryID, c.CategoryName;

-- b
select CategoryName from ViewBookCountByCategory
where TotalBooks = (select max(TotalBooks) from ViewBookCountByCategory);

-- Câu 5
-- a
delimiter //

create procedure GetMostBorrowedBook(IN varCategoryID VARCHAR(5))
begin 
	select b.BookID, b.Title, count(bw.BookID) as BwCount
    from Book b
    join Borrow bw on bw.BookID = b.BookID
    where b.CategoryID = varCategoryID
    group by b.BookID, b.Title
    order by BwCount DESC
    LIMIT 1;
end //

delimiter ;

-- b
CALL GetMostBorrowedBook('C0001');