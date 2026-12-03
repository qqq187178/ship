xxlCellMag={}

function xxlCellMag:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.cellTb={}
    self.glTb={}
    self.touchState="waitBegan"
    return nc
end

function xxlCellMag:dispose()
    self.touchState="waitBegan"
    for k,v in pairs(self.cellTb) do
        v:dispose()
    end
    self.cellTb={}
    self.glTb={}
    
    self.instance=nil
end

function xxlCellMag:ins()
    if self.instance == nil then
        self.instance = self:new()
    end
    return self.instance
end

function xxlCellMag:getCellTb()
    return self.cellTb
end

function xxlCellMag:setCellTb(cellTb)
    self.cellTb=cellTb
end

function xxlCellMag:getGlTb()
    return self.glTb
end

-- 根据每个颜色概率，生成100个数，用于随机
function xxlCellMag:setGlTb(tb)
    self.glTb={}
    for k,v in pairs(tb) do
        for i=1,v*100 do
            table.insert(self.glTb, k)
        end
    end
    -- G_dayin(self.glTb)
    self.glTb=self.glTb
end

-- 初始化地图信息
function xxlCellMag:initMap(mapLayer, layerNum, sy, sceneVo, saveVoTb)
    self:setGlTb(sceneVo.colorRate)
    mapLayer:setTouchEnabled(true)
    local function tmpHandler(...)
       return self:touchEvent(...)
    end
    mapLayer:registerScriptTouchHandler(tmpHandler,false,-(layerNum-1)*20-10,false)
    XXL_getScale9Sp(mapLayer, ccp(20, 0), "xxl_p_fightScene.png", CCRect(200,180,1,1), CCSizeMake(600, 450), {anchorCcp=ccp(0,0), childNum=1} )
    
    self.cellMapSp = XXL_getBatchNode("public/xxl/xxlMap.png")
    XXL_setA(self.cellMapSp, ccp(0,0))
    XXL_setP(self.cellMapSp, ccp(80, 60))
    mapLayer:addChild(self.cellMapSp,2)
    self.mapLayer=mapLayer

    self.mapX=80
    self.mapY=sy+60
    self.touchRect=XXL_getRect(self.mapX-XC_cellW*0.5, self.mapY-XC_cellW*0.5, XC_lNum*XC_cellW, XC_hNum*XC_cellW)
    self:makeMap(saveVoTb)
end

function xxlCellMag:tick()
    -- print("xxx.,",self.touchState)
end

-- 地图事件
function xxlCellMag:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchState~="waitBegan" or self.touchRect:containsPoint(ccp(x,y))==false then
            return 0
        end
        self.touchState="waitMove"
        -- print("按下坐标点信息...", x, y, self.touchRect.origin.x, self.touchRect.origin.y, self.touchRect.size.width, self.touchRect.size.height)
        self.oldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
    
        return 1
    elseif fn=="moved" then
        if self.touchState~="waitMove" then
             do return end
        end
        xxlCellVoApi:checkMove(self.oldPos, touch)

    elseif fn=="ended" then
        if self.touchState=="moving" then
             do return end
        end
        self.touchState="waitBegan"
    else
    end
end

-- 生成一个新地图
-- 地图生成后，所有格子相当于一个容器，变化和操作的只是格子里面的图片
function xxlCellMag:makeMap(saveVoTb)
    -- 挨个随机颜色，判断左侧和下方两个方向，因为地图是从左从下开始生成的，挨着的不能有连续的同色，否则剔除该颜色，从新随机
    -- 生成地图后判断是否死地图，是的话从新随机

    local hNum=XC_hNum
    local lNum=XC_lNum
    local cellW=XC_cellW
    local totalLen=hNum*lNum
    self.cellTb={}
    for idx=1,totalLen do
        local newVo=xxlCellVo:new(self.cellMapSp, idx, self.cellTb, self.mapX, self.mapY)

        if saveVoTb then
            for m,n in pairs(saveVoTb) do
                -- print("aaa....", n.id, idx)
                if n.id==idx then
                    newVo.type=n.type
                    newVo.colorType=n.type
                    newVo.pic=XC_getCellType(n.type)
                    newVo.attNum=xxlSoliderMag:ins():getAttTb()[n.type] or 0
                    newVo.zType=n.zType
                    newVo.isXc=n.isXc
                    newVo.isHc=n.isHc
                    newVo.lpType=n.lpType
                    newVo.isPass=n.isPass
                end
            end
        end

        local cell=xxlCell:new(newVo)
        local cellSp=cell:init()
        cell:addSpecialEff()
        table.insert(self.cellTb, cell)

        -- --test--
        -- local xxsp=self.mapLayer
        -- cell.lb=G_addLb(xxsp, ccp(newVo.sx+80,newVo.sy+80), newVo.id.."/"..newVo.type, 20, {anchorCcp=ccp(0.5,1), childNum=100})
        -- --test--
    end

    -- 生成需要完整地图才能得到的数据
    for k,v in pairs(self.cellTb) do
        v.vo:initVo(self.cellTb)
    end
end

-- 重制地图
function xxlCellMag:resetMap(colorRate)
    self:setGlTb(colorRate)
    for k,v in pairs(self.cellTb) do
        v:dispose()
    end
    self:makeMap()
end

-- function xxlCellMag:testLog()
--     for k,v in pairs(self.cellTb) do
--         local left=v.vo.leftCell
--         local right=v.vo.rightCell
--         if left and right then
--             v.lb:setString(v.vo.id.."/"..v.vo.type)
--         end
--     end
-- end


