--自定义封装的Loc 类
--PS : 不能使用 #Loc 
Loc = {
    _TYPE = "Loc",
    [1] = 0 , --x(兼容)
    [2] = 0 , --y(兼容)
    x = 0 , 
    y = 0,
}

--面向对象
function Loc:New(x , y)
    local temp = {}
    setmetatable(temp, self)
    self.__index = self
    --
    temp[1] = x 
    temp[2] = y 
    --
    temp.x = x 
    temp.y = y 
    -- print('创建成功：' .. temp:ToString())
    return temp
end

--转变成数组
function Loc:ToArray()
    return {self.x , self.y}
end

function Loc:ToString()
   return 'x：'..self.x .. ' y：' ..self.y
end

------对外暴露接口-------

---Loc.Create 创建一个点
---@param x 
---@param y 
---@return 
function Loc.Create(x , y)
    return Loc:New(x , y)
end

function Loc.GetX(loc)
    if loc._TYPE ~= "Loc" then
        loc = Loc:New(loc[1], loc[2])
    end 
    return loc.x
end

function Loc.GetY(loc)
    if loc._TYPE ~= "Loc" then
        loc = Loc:New(loc[1], loc[2])
    end 
    return loc.y
end





