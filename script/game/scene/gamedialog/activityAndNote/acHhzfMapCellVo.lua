-- 幻海争锋地图，海面纯展示层
acHhzfMapCellVo={}
function acHhzfMapCellVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.cellTb={}
    nc.mapRect = {x1=0, x2=0, y1=0, y2=0}
    return nc
end

function acHhzfMapCellVo:dispose()
    -- G_rj("public/sio/zjdmx_fight_map.png")
    if self.fishVo then
        self.fishVo:dispose()
    end
    if self.fishVo2 then
        self.fishVo2:dispose()
    end
    for k,v in pairs(self.cellTb) do
        for m,n in pairs(v) do
            n:removeFromParentAndCleanup(true)
            n=nil
        end
    end
end

function acHhzfMapCellVo:initMap(moveLayer, cellLayer, buildingLayer)
    local fightVoApi = acHhzfVoApi:getFightVoApi()
    self.lw2 = fightVoApi.mapW --宽多少格子
    self.lh2 = fightVoApi.mapH
    self.cw = fightVoApi.cellW
    self.ch = fightVoApi.cellH
    self.aw = self.cw --屏幕周边额外铺设距离，cw是为了保证数据能显示多一个格子，防止半个格子在屏幕上，看不到数据
    self.moveLayer = moveLayer
    self.cellLayer = cellLayer
    self.mapW = self.lw2 * self.cw
    self.mapH = self.lh2 * self.ch

    self.pw = 172 --地图格子图片的宽度
    self.ph = 110
    local mx=-self.aw --铺图起始坐标
    local mix=1
    local wn=math.ceil(G_SW/self.pw)+1 --计算多少张图可以覆盖屏幕
    local hn=math.ceil(G_SH/self.ph)+1
    while mx<G_SW+self.aw or mix<=wn do
        local my=-self.aw
        local miy=1
        if self.cellTb[mix]==nil then
            self.cellTb[mix]={}
        end
        while my<G_SH+self.aw or miy<=hn do
            -- local sp=G_addSp_noPlist(cellLayer, "public/sio/zjdmx_fight_map.png", ccp(mx,my), {anchorCcp=ccp(0, 0), childNum=1})
            local sp=G_addOneEff(cellLayer, ccp(mx+self.cw*0.5,self.ch*0.5), 10, "ac_hhzf_map_cell", {delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=1, isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            -- sp.idx=mix.."-"..miy
            -- G_addLb(sp, G_getC(sp), mix.."-"..miy, 28, { anchorCcp = ccp(0.5, 0.5), fColor=G_ColorRed})
            -- G_addOneEff(sp, G_getC(sp), 10, "zjdmx_fight_map_eff", {delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=1, isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            self.cellTb[mix][miy]=sp
            my=my+self.ph
            miy=miy+1
        end
        mx=mx+self.pw
        mix=mix+1
    end
    self.lw=#self.cellTb
    self.lh=#self.cellTb[1]

    -- 王城图片
    local pos = ccp(self.mapW*0.5-self.cw, self.mapH*0.5-self.ch+50)
    local wcSp = G_addSp(buildingLayer, pos, "ac_hhzf_map_build4.png", {anchorCcp=ccp(0.5, 0.5), childNum=9, scale=1.5})
    self.headNode = G_addSp(wcSp, ccp(G_getW(wcSp)*0.42,G_getH(wcSp)-50), "ac_hhzf_fight_wc_headBkg.png", {anchorCcp=ccp(0.5,0.5), childNum=10})
    self.headNode:setScale(1/1.5)
    G_addSp(wcSp, ccp(G_getW(wcSp)*0.5,G_getH(wcSp)*0.5-50), "ac_hhzf_map_wather_m0.png", {anchorCcp=ccp(0.5,0.5), childNum=-1})
    G_addOneEff(wcSp, G_getC(wcSp), 10, "ac_hhzf_map_build4_eff", {delay = 0.1, isblend=false})
    local nameBkg = G_addSp(wcSp, ccp(G_getW(wcSp)*0.5, 0), "ac_hhzf_fight_nameBkg.png", {anchorCcp=ccp(0.5,0), childNum=11, scale=0.9})
    -- local nx = pos.x - G_getW(wcSp)*0.5 + G_getPx(nameBkg)-G_getW(nameBkg)*0.5-32
    -- local ny = pos.y - G_getH(wcSp)*0.5 + G_getPy(nameBkg)+G_getH(nameBkg)*0.5-45
    local lv = G_addLb(nameBkg, ccp(23, G_getH(nameBkg)*0.5), 99, 16, {anchorCcp=ccp(0.5, 0.5), childNum=12})
    local name = G_addWrapLb(nameBkg, ccp(40, G_getH(nameBkg)*0.5), getlocal("ac_hhzf_map_islane_4"), G_getLS(16,12), 120, {anchorCcp=ccp(0, 0.5), lbType="center", childNum=13})
    self:refreshWcHead()
    self:initStone()

    -- test --
    -- local cw = self.cw
    -- local ch = self.ch
    -- for i=1,100 do
    --     for j=1,100 do
    --         local sp = G_addSp(moveLayer, ccp(i*cw, j*ch), "iconBg_gray.png", {anchorCcp=ccp(1,1), childNum=2, opacity=80})
    --         sp:setScaleX(cw/G_getW(sp))
    --         sp:setScaleY(ch/G_getH(sp))
    --         G_addLb(sp, G_getC(sp), i.."-"..j.."\n"..(i*cw).."\n"..(j*ch), 22, {anchorCcp=ccp(0.5, 0.5), fColor=G_ColorRed})
    --     end
    -- end
end

function acHhzfMapCellVo:checkMove(x,y,isCheckData, reSetMap)
    -- 是否重置地图，小地图跳转的时候需要
    if reSetMap then
        local mx=-self.aw-x --铺图起始坐标
        for i=1,#self.cellTb do
            local ctb = self.cellTb[i]
            local my=-self.aw-y --铺图起始坐标
            for j=1,#ctb do
                self.cellTb[i][j]:setPosition(mx, my)
                my=my+self.ph
            end
            mx=mx+self.pw
        end
    end

    if x>self.aw then
        x=self.aw
    elseif x<G_SW-self.mapW-self.aw then
        x=G_SW-self.mapW-self.aw
    end

    if y>self.aw then
        y=self.aw
    elseif y<G_SH-self.mapH-self.aw then
        y=G_SH-self.mapH-self.aw
    end
    self.moveLayer:setPosition(x, y)

    local mx = x
    local my = y
    local aw=self.aw
    local lx=-aw
    local rx=G_SW+aw
    local ty=G_SH+aw
    local by=-aw

    local cellSp1=self.cellTb[1][1] --左下角格子
    local cellSp2=self.cellTb[self.lw][self.lh] --右上角格子
    local x1=G_getPx(cellSp1)
    local x2=G_getPx(cellSp2)
    local y1=G_getPy(cellSp1)
    local y2=G_getPy(cellSp2)
    local clx=x1+mx+self.pw
    local crx=x2+mx
    local cty=y2+my
    local cby=y1+my+self.ph

    -- 左侧出屏幕或右侧出屏幕
    if clx<lx then
        local tb=table.remove(self.cellTb, 1)
        for k,v in pairs(tb) do
            v:setPositionX(x2+self.pw)
        end
        table.insert(self.cellTb, tb)
    elseif crx>rx then
        local tb=table.remove(self.cellTb, self.lw)
        for k,v in pairs(tb) do
            v:setPositionX(x1-self.pw)
        end
        table.insert(self.cellTb, 1, tb)
    end

    -- 下方出屏幕或上方出屏幕
    if cby<by then
        for k,v in pairs(self.cellTb) do
            local cellSp=table.remove(v, 1)
            cellSp:setPositionY(y2+self.ph)
            table.insert(self.cellTb[k], cellSp)
        end
    elseif cty>ty then
        for k,v in pairs(self.cellTb) do
            local cellSp=table.remove(v, self.lh)
            cellSp:setPositionY(y1-self.ph)
            table.insert(self.cellTb[k], 1, cellSp)
        end
    end

    -- 每次移动完地图后，地图是实际显示范围，用来计算数据请求范围
    local x1=-G_getPx(self.moveLayer)-aw
    local x2=x1+G_SW+aw*2
    local y1=-G_getPy(self.moveLayer)-aw
    local y2=y1+G_SH+aw*2
    local mapRect = {x1=x1, x2=x2, y1=y1, y2=y2}

    local rect = {}
    rect.x1 = math.floor(mapRect.x1/self.cw)
    rect.x2 = math.ceil(mapRect.x2/self.cw)
    rect.y1 = math.floor(mapRect.y1/self.ch)
    rect.y2 = math.ceil(mapRect.y2/self.ch)

    if isCheckData==true then
        self.mapRect = rect
        acHhzfVoApi:refreshMap(rect)
    end

    if self.fishVo==nil then
        self:showFishEff(mapRect)
    else
        self.fishVo:setScreenRect(mapRect)
    end

    if self.fishVo2==nil then
        self:showFishEff2(mapRect)
    else
        self.fishVo2:setScreenRect(mapRect)
    end

    local uiVo = acHhzfVoApi:getFightVoApi():getMapUiVo()
    if uiVo then
        local mx = -G_getPx(self.moveLayer)+G_SW*0.5
        local my = -G_getPy(self.moveLayer)+G_SH*0.5
        local vo = acHhzfVoApi:getAcVo()
        local playerX = tonumber(vo.x)
        local playerY = tonumber(vo.y)
        mx = math.ceil(mx/self.cw)
        my = math.ceil(my/self.ch)
        uiVo:directSignMove(mx, my, playerX, playerY)
    end
end

-- 刷新当前屏幕内数据，保持玩家镜头不动
function acHhzfMapCellVo:refreshCurMapUi()
    local aw=self.aw
    local x1=-G_getPx(self.moveLayer)-aw
    local x2=x1+G_SW+aw*2
    local y1=-G_getPy(self.moveLayer)-aw
    local y2=y1+G_SH+aw*2
    local mapRect = {x1=x1, x2=x2, y1=y1, y2=y2}

    local rect = {}
    rect.x1 = math.floor(mapRect.x1/self.cw)
    rect.x2 = math.ceil(mapRect.x2/self.cw)
    rect.y1 = math.floor(mapRect.y1/self.ch)
    rect.y2 = math.ceil(mapRect.y2/self.ch)

    acHhzfVoApi:refreshMap(rect)
end

-- 检查行军线是否在屏幕内
function acHhzfMapCellVo:checkLine(sx, sy, ex, ey)
    local x1 = self.mapRect.x1
    local x2 = self.mapRect.x2
    local y1 = self.mapRect.y1
    local y2 = self.mapRect.y2

    local line0={x1=sx, y1=sy, x2=ex, y2=ey}
    local line1={x1=x1, y1=y1, x2=x2, y2=y1}
    local line2={x1=x2, y1=y1, x2=x2, y2=y2}
    local line3={x1=x2, y1=y2, x2=x1, y2=y2}
    local line4={x1=x1, y1=y2, x2=x1, y2=y1}
    local isHit = false
    if G_linesIntersect(line0, line1)==true then
        return true
    end
    if G_linesIntersect(line0, line2)==true then
        return true
    end
    if G_linesIntersect(line0, line3)==true then
        return true
    end
    if G_linesIntersect(line0, line4)==true then
        return true
    end
    if Math_checkContainsPoint2(x1,y1,x2,y2, sx, sy)==true then
        return true
    end
    if Math_checkContainsPoint2(x1,y1,x2,y2, ex, ey)==true then
        return true
    end
    return false
end

-- 检查地块是否在屏幕内
function acHhzfMapCellVo:checkMapCell(cellId)
    local x = (tonumber(cellId)%self.lh2)-1
    local y = (math.ceil(tonumber(cellId)/self.lw2))-1
    local x1 = self.mapRect.x1
    local x2 = self.mapRect.x2
    local y1 = self.mapRect.y1
    local y2 = self.mapRect.y2

    return x>x1 and x<x2 and y>y1 and y<y2
end

-- 检查地块是否在屏幕内
function acHhzfMapCellVo:checkMapCell2(x,y)
    local x1 = self.mapRect.x1
    local x2 = self.mapRect.x2
    local y1 = self.mapRect.y1
    local y2 = self.mapRect.y2

    return x>x1 and x<x2 and y>y1 and y<y2
end

function acHhzfMapCellVo:fastTick(dt)
    -- self:updateFish(dt)
    if self.fishVo then
        self.fishVo:update(dt)
    end
    if self.fishVo2 then
        self.fishVo2:update(dt)
    end
end

-- 初始化地图上的石头景观
function acHhzfMapCellVo:initStone()
    -- 最大的石头宽高为限
    -- 从0，0点随机平铺？
    local pw = 600
    local ph = 600
    local lx = math.ceil(self.mapW/pw)
    local ly = math.ceil(self.mapH/ph)
    for i=1,lx do
        for j=1,ly do
            local ranomNum = math.random(1,6)
            local stoneSp = G_addSp(self.cellLayer, ccp(i*pw, j*ph), "ac_hhzf_map_stone"..ranomNum..".png", {anchorCcp=ccp(0, 0), childNum=2})
        end
    end
end

-- 播放鱼游动效果
function acHhzfMapCellVo:showFishEff(mapRect)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapFishVo"
    self.fishVo=acHhzfMapFishVo:new()
    -- 设置参数
    self.fishVo:setScreenRect(mapRect) -- 设置屏幕区域
    self.fishVo:setSpawnInterval(3) -- 每3秒刷出一群鱼
    self.fishVo:setMaxSwarms(3) -- 最多3群鱼同时存在
    -- 开始鱼群动画
    self.fishVo:start(self.cellLayer) -- self 为当前场景节点
end

-- 播放鱼游动效果
function acHhzfMapCellVo:showFishEff2(mapRect)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapFishVo"
    self.fishVo2=acHhzfMapFishVo:new()
    -- 设置参数
    self.fishVo2:setScreenRect(mapRect) -- 设置屏幕区域
    self.fishVo2:setSpawnInterval(3) -- 每3秒刷出一群鱼
    self.fishVo2:setMaxSwarms(3) -- 最多3群鱼同时存在
    -- 开始鱼群动画
    self.fishVo2:start(self.cellLayer) -- self 为当前场景节点
end

function acHhzfMapCellVo:refreshWcHead()
    if self.headNode then
        self.headNode:removeAllChildrenWithCleanup(true)

        local vo = acHhzfVoApi:getAcVo()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData2(data)
            if ret==true then
                local name = sData.data and sData.data.nickname
                local pic = sData.data and sData.data.pic
                local apic = sData.data and sData.data.apic
                local bpic = sData.data and sData.data.bpic

                local photoSp = playerVoApi:getPhotoContainer(pic,apic,bpic,vo.win,"ui22_headBorder.png")
                photoSp:setAnchorPoint(ccp(0.5,0.5))
                photoSp:setScale(70/photoSp:getContentSize().height)
                photoSp:setPosition(35, 58)
                self.headNode:addChild(photoSp,4)

                local nameBkg = G_addSp(self.headNode, ccp(60, -160), "ac_hhzf_fight_wc_nameBkg.png", {anchorCcp=ccp(0.5,0), childNum=11})
                local name = G_addLb(nameBkg, G_getC(nameBkg), getlocal("ac_hhzf_map_islane_sd_sbNam10", {name}), G_getLS(18,16), {anchorCcp=ccp(0.5, 0.5)})
                
            end
        end
        if vo.win and vo.win>0 then
            self.headNode:setVisible(true)
            socketHelper2:seawarserver_getaum(realSwitchSubTab, vo.win)
        else
            self.headNode:setVisible(false)
        end
    end
end