sioMapVo={}
function sioMapVo:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.mapLayer=sioFightVoApi:getMapScene()
    nc.cellTb={}
    nc.aw=100 --屏幕周边额外铺设距离
    nc.lw=0 --宽多少格子
    nc.lh=0 --高多少格子
    return nc
end

function sioMapVo:initMap(mapId)
    self.mapCfg=sioFightVoApi:getCfg().mapList[mapId]
    -- local mapW=mapCfg.w
    -- local mapH=mapCfg.h
    -- self.fightScene:setPosition(G_SW-mapW*0.5, G_SH-mapH*0.5)

    if self.mapCfg.type==1 then
        self:initMap1(self.mapCfg)
    elseif self.mapCfg.type==2 then
        self:initMap2(self.mapCfg)
    end
end

function sioMapVo:initMap1(mapCfg)
    local moveLayer=sioFightVoApi:getMoveLayer()
    moveLayer:setContentSize(CCSizeMake(self.mapCfg.w, self.mapCfg.h))

    -- 最大支持缩放比例0.5
    local mw = G_SW/0.5
    local mh = G_SH/0.5
    -- local moveLayer = sioFightVoApi:getMoveLayer()
    -- moveLayer:setPosition(-self.mapCfg.w*0.5+mw*0.5, -self.mapCfg.h*0.5+mh*0.5)

    -- 写死了，初始化默认为大地图中央
    local sx = -self.mapCfg.w*0.5+mw*0.5
    local sy = -self.mapCfg.h*0.5+mh*0.5
    local mapPic="public/sio/zjdmx_fight_map.png"
    local cellSp = LuaCCSprite:createWithFileName(mapPic, function()end)
    self.cw=G_getW(cellSp)
    self.ch=G_getH(cellSp)
    local addW=self.aw
    local mx=-sx-addW
    local mix=1
    cellSp=nil
    local wn=math.ceil(mw/self.cw)+1
    local hn=math.ceil(mh/self.ch)+1
    -- print("地图初始化：", mx, my, sx, sy, self.cw, self.ch, mw, mh, wn, hn)
    while mx<mw+addW or mix<=wn do
        local my=-sy-addW
        local miy=1
        if self.cellTb[mix]==nil then
            self.cellTb[mix]={}
        end
        while my<mh+addW or miy<=hn do
            -- local lx=(mix-1)%mapCfg.cell[2]
            -- local ly=((miy-1)%mapCfg.cell[3])+1
            local sp=G_addSp_noPlist(self.mapLayer, mapPic, ccp(mx,my), {anchorCcp=ccp(0, 0)})
            sp.idx=mix.."-"..miy
            -- print("铺设坐标...", mx, my, mix.."-"..miy)
            -- test
            -- G_addLb(sp, G_getC(sp), mix.."-"..miy.."\n"..mx..my, 28, { anchorCcp = ccp(0.5, 0.5), fColor=G_ColorRed})
            G_addOneEff(sp, G_getC(sp), 10, "zjdmx_fight_map_eff", {delay=0.1, anchorCcp=ccp(0.5,0.5), chilNum=1, isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            self.cellTb[mix][miy]=sp
            my=my+self.ch
            miy=miy+1
        end
        mx=mx+self.cw
        mix=mix+1
    end
    self.lw=#self.cellTb
    self.lh=#self.cellTb[1]

    self:checkMove(0,0)
end

function sioMapVo:initMap2(mapCfg)
    local mapSp=G_addSp_noPlist(self.mapLayer, "public/sio/map/sioMap"..mapCfg.cell[1]..".jpg", ccp(0,0), {anchorCcp=ccp(0, 0), childNum=1})
    if self.mapCfg.w==0 then
        self.mapCfg.w=G_getW(mapSp)
    end
    if self.mapCfg.h==0 then
        self.mapCfg.h=G_getH(mapSp)
    end
    self:checkMove(0,0)
end

function sioMapVo:checkPlayerMove(x,y,ax,ay)
    if self.mapCfg.type==1 then
        if self.mapCfg.w==0 and self.mapCfg.h==0 then
            return self:checkPlayerMove1(x,y,ax,ay)
        else
            return self:checkPlayerMove2(x,y,ax,ay)
        end
    elseif self.mapCfg.type==2 then
        return self:checkPlayerMove2(x,y,ax,ay)
    end
end

function sioMapVo:checkPlayerMove1(x,y,ax,ay)
    local moveLayer=sioFightVoApi:getMoveLayer()
    local fx=G_getPx(moveLayer)-ax
    local fy=G_getPy(moveLayer)-ay
    moveLayer:setPosition(fx, fy)

    self:checkMove(fx, fy)
    return x, y
end

function sioMapVo:checkPlayerMove2(x,y,ax,ay)
    local mapScale = sioFightVoApi:getMapScale()
    local moveLayer=sioFightVoApi:getMoveLayer()
    local playerVo=sioFightVoApi:getPlayerVo()
    local fx=G_getPx(moveLayer)
    local fy=G_getPy(moveLayer)
    local mw = G_SW/mapScale
    local mh = G_SH/mapScale
    -- print("检测移动,,,", fx, fy, playerVo.x, playerVo.y, mapScale)

    local function getLimit2(xx,yy,rx,ry)
        local isGox=false
        local isGoy=false
        if xx<rx then
            xx=rx
        elseif xx>self.mapCfg.w-rx then
            xx=self.mapCfg.w-rx
        end

        if yy<ry then
            yy=ry
        elseif yy>self.mapCfg.h-ry then
            yy=self.mapCfg.h-ry
        end
        return xx,yy
    end

    x,y=getLimit2(x, y, playerVo.r, playerVo.r)
-- print("玩家坐标检测完毕", x, y)
    local mpx = x*mapScale
    local mpy = y*mapScale
    ax = ax *mapScale
    ay = ay *mapScale
    -- print("move....x", mpx, fx, G_SW*0.5, ax)
    if mpx+fx>G_SW*0.5 and ax>0 then
        fx=G_getPx(moveLayer)-ax
    elseif mpx+fx<G_SW*0.5 and ax<0 then
        fx=G_getPx(moveLayer)-ax
    end
    -- print("fx..",fx)
-- print("move....mpy", mpy, fy, G_SH*0.5, ay)
    if mpy+fy>G_SH*0.5 and ay>0 then
        fy=G_getPy(moveLayer)-ay
    elseif mpy+fy<G_SH*0.5 and ay<0 then
        fy=G_getPy(moveLayer)-ay
    end
    -- print("fy..",fy)

    local function getLimit1(xx,yy,rx,ry)
        if xx>0 then
            xx=0
        elseif xx<G_SW-rx then
            -- print("xxxxx...", xx, G_SW, rx)
            xx=G_SW-rx
        end

        if yy>0 then
            yy=0
        elseif yy<G_SH-ry then
            yy=G_SH-ry
        end
        return xx,yy
    end
    -- print("检测地图移动", fx, fy)
    fx,fy=getLimit1(fx, fy, self.mapCfg.w*mapScale, self.mapCfg.h*mapScale)
    -- print("检测完毕地图", fx, fy)
    moveLayer:setPosition(fx, fy)

    self:checkMove(fx,fy)
    return x, y
end

function sioMapVo:checkMove(mx, my)
    if self.mapCfg.type==1 then
        self:checkMove1(mx, my)
    elseif self.mapCfg.type==2 then
        self:checkMove2(mx, my)
    end
end

function sioMapVo:checkMove2(mx, my)
    local mapW=self.mapCfg.w
    local mapH=self.mapCfg.h

    sioFightVoApi:setCurMapRect({lx=0, rx=mapW, by=0, ty=mapH})
end

function sioMapVo:checkMove1(mx, my)
    local mapScale = sioFightVoApi:getMapScale()
    local mw = G_SW/mapScale
    local mh = G_SH/mapScale
    mx = mx/mapScale
    my = my/mapScale

    local aw=self.aw
    local lx=-aw
    local rx=mw+aw
    local ty=mh+aw
    local by=-aw

    local cellSp1=self.cellTb[1][1] --左下角格子
    local cellSp2=self.cellTb[self.lw][self.lh] --右上角格子
    local x1=G_getPx(cellSp1)
    local x2=G_getPx(cellSp2)
    local y1=G_getPy(cellSp1)
    local y2=G_getPy(cellSp2)
    local clx=x1+mx+G_getW(cellSp1)
    local crx=x2+mx
    local cty=y2+my
    local cby=y1+my+G_getH(cellSp1)

    -- 左侧出屏幕或右侧出屏幕
    if clx<lx then
        local tb=table.remove(self.cellTb, 1)
        for k,v in pairs(tb) do
            v:setPositionX(x2+self.cw)
        end
        table.insert(self.cellTb, tb)
    elseif crx>rx then
        local tb=table.remove(self.cellTb, self.lw)
        for k,v in pairs(tb) do
            v:setPositionX(x1-self.cw)
        end
        table.insert(self.cellTb, 1, tb)
    end

    -- 下方出屏幕或上方出屏幕
    if cby<by then
        for k,v in pairs(self.cellTb) do
            local cellSp=table.remove(v, 1)
            cellSp:setPositionY(y2+self.ch)
            table.insert(self.cellTb[k], cellSp)
        end
    elseif cty>ty then
        for k,v in pairs(self.cellTb) do
            local cellSp=table.remove(v, self.lh)
            cellSp:setPositionY(y1-self.ch)
            table.insert(self.cellTb[k], 1, cellSp)
        end
    end

    local moveLayer=sioFightVoApi:getMoveLayer()
    local x1=-G_getPx(moveLayer)-self.aw
    local x2=x1+mw+self.aw*2
    local y1=-G_getPy(moveLayer)-self.aw
    local y2=y1+mh+self.aw*2
    sioFightVoApi:setCurMapRect({lx=x1, rx=x2, by=y1, ty=y2})
end


function sioMapVo:scaleMap(scale)
    local moveLayer=sioFightVoApi:getMoveLayer()
    local mx = G_getPx(moveLayer)
    local my = G_getPy(moveLayer)
    local oldScale = moveLayer:getScale() 

    moveLayer:setScale(scale)

    local needX = self.mapCfg.w*(oldScale-scale)*0.5
    local needY = self.mapCfg.h*(oldScale-scale)*0.5
    local sx = mx + needX
    local sy = my + needY
    -- print("需要移动..", mx, my, sx, sy)
    if sx>0 then
        sx=0
    elseif sx<G_SW-self.mapCfg.w*scale then
        sx=G_SW-self.mapCfg.w*scale
    end

    if sy>0 then
        sy=0
    elseif sy<G_SH-self.mapCfg.h*scale then
        sy=G_SH-self.mapCfg.h*scale
    end
    self:checkMove(sx, sy)
    moveLayer:setPosition(sx, sy)
    -- print("实际移动", sx, sy)
end

function sioMapVo:dispose()
    G_rj("public/sio/zjdmx_fight_map.png")
    for k,v in pairs(self.cellTb) do
        for m,n in pairs(v) do
            n:removeFromParentAndCleanup(true)
            n=nil
        end
    end
end

