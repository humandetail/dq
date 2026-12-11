Test_Mode = {}

--创建大量测试道具
local fshopTest = {'i305','i311','i321','i303','i317','i323','i324','i315','i331','i333','i321'}
local DaoTest = {GetId('i131'), GetId('i132'), GetId('i133'), GetId('i134'), GetId('i262'), GetId('i263'), GetId('i350'), GetId('i351'), GetId('i352'), GetId('i353'), GetId('i354'), GetId('i355'), GetId('i356')}

function Test_Mode.Init()
    local locx = -500
    local locy = 1300
    for index = 1, 30 do
        CreateItem(GetId('i264'), locx, locy)
    end
    locx = locx + 500
    for index, value in ipairs(fshopTest) do
        CreateItem(GetId(value), locx, locy)
        CreateItem(GetId(value), locx, locy)
        CreateItem(GetId(value), locx, locy)
        CreateItem(GetId(value), locx, locy)
    end
    locx = locx + 500
    for index, value in ipairs(Shop_BOSS_Item_Arr) do
        CreateItem(value, locx, locy)
        CreateItem(value, locx, locy)
    end

    locx = locx + 500
    for index, value in ipairs(DaoTest) do
        CreateItem(value, locx, locy)
        CreateItem(value, locx, locy)
        CreateItem(value, locx, locy)
    end
    locx = locx + 500
    CreateItem(GetId("i512"), locx, locy)
    CreateItem(GetId("i512"), locx, locy)
end