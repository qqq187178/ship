TDCell = {}

function TDCell:new(vo)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    nc.vo=vo
    nc.cellSp=nil
    nc.timeLb=nil
    nc.tower=nil
    nc.lineSp=nil
    return nc
end

function TDCell:init(layerNum)
	local vo=self.vo
    self.vo.cell=self
    self.layerNum=layerNum
    local parentSp=TDMapVoApi:getMapMainNode()
    -- 获取造塔点
    if self.vo.type==1 then
        local function buildFun()
            self:buildFun()
        end
        parentSp=TDMapVoApi:getMapCellNode()
        self.cellSp=G_addSp(parentSp, ccp(vo.sx,vo.sy), vo.pic, {layerNum=layerNum, touchNum=2, callFun=buildFun, anchorCcp=ccp(0.5,0.5)})
        -- self.cellSp:setScale(1.2)
        -- local csp=G_addSp(self.cellSp, ccp(G_getW(self.cellSp)*0.5, 0), vo.pic, {layerNum=layerNum, touchNum=2, callFun=buildFun, anchorCcp=ccp(0.5,0.1), opacity=0})
        -- csp:setScaleY(3.2)
        -- csp:setScaleX(1.3)

    elseif vo.pic~="" and vo.pic then
        print("fjsdlfjdslfjdslfdjs", self.vo.pid, self.vo.id, self.vo.type)
        self.cellSp=G_addSp(parentSp, ccp(vo.sx,vo.sy), vo.pic, {anchorCcp=ccp(0.5,0.5)})
    end
    -- if self.vo.type>1 then
    --     self.cellSp:setOpacity(100)
    -- end
    -- self.cellSp:setScale(vo.cellW/G_getW(self.cellSp))

    -- 设置路径起点
    if vo.type>10 and vo. type<100 then
        TDMapSceneVoApi:setStartCell(self)
    elseif vo.type==1 then
        TDMapSceneVoApi:setBuildCell(self)
    end

    -- self.nextTimeLb=G_addLb(self.UiLayer, ccp(100,uiSy), getlocal("td_lb2",{0}), G_getLS(22,18), {anchorCcp=ccp(0,0.5)})
    -- local nextStartTime=TDBirthplaceCtr:getNextStartTime()
    -- self.nextTimeLb:setString(getlocal("td_lb2",{nextStartTime}))

    return self.cellSp
end

function TDCell:dispose()
    if self.lineSp then
        self.lineSp:stopAllActions()
        self.lineSp:removeFromParentAndCleanup(true)
        self.lineSp=nil
    end
    if self.cellSp then
        self.cellSp:removeFromParentAndCleanup(true)
        self.cellSp=nil
    end
    if self.timeLb then
        self.timeLb:removeFromParentAndCleanup(true)
        self.timeLb=nil
    end
    self.makeIdx=1
    self.makeTime=nil
    self.makeTimeTb=nil
    self.monsterTb=nil
    self.needTime=0
    self.vo=nil
    self.tower=nil
    self=nil
end

function TDCell:setTower(tower)
    self.tower=tower
    self.tower:addSelf()
end

--以下作为路-----
function TDCell:showLine(nextCell)
    if nextCell then
        local targetX=nextCell.vo.sx
        local targetY=nextCell.vo.sy
        local curX=self.vo.sx
        local curY=self.vo.sy
        
        local x1,y1,x2,y2=curX,curY,targetX,targetY
        local r=math.atan2(y2-y1,x2-x1)*180/math.pi
        local disNum=math.sqrt(math.pow((y2-y1),2)+math.pow((x2-x1),2))

        r=r==0 and 0 or math.floor(-1*r)
        if r<0 then
            r=360+r
        end

        local parentSp=TDMapVoApi:getMapCellNode()
        self.lineSp=G_addSp(parentSp, ccp(self.vo.sx,self.vo.sy), "td_arrow.png", {anchorCcp=ccp(0.5,0.5)})
        -- self.lineSp:setScaleX(disNum/G_getW(self.lineSp))
        self.lineSp:setRotation(r)

        if r%90==0 and G_td2==1 then
            G_td2=2
            self.lineSp:setOpacity(0)
        else
            G_td2=1
            local acArr=CCArray:create()
            local fadeOut=CCFadeOut:create(1)
            local fadeIn=CCFadeIn:create(1)
            acArr:addObject(fadeOut)
            acArr:addObject(fadeIn)
            local seq=CCSequence:create(acArr)
            self.lineSp:runAction(CCRepeatForever:create(seq))
        end
    end
end

-- 以上作为路-----

--以下作为建造点-----
function TDCell:buildFun()
    if self.tower==nil then
        TDMapSceneVoApi:addBuildPanel(self)
    else
        TDMapSceneVoApi:addLevelUpPanel(self)
    end
end

function TDCell:removeBuild()
    self.tower:removeSelf()
    self.tower=nil
end

-- 以上作为建造点-----


--以下作为出生点-----
-- 开始造兵
function TDCell:makeMonster(bCfg, isShowTime)
    if bCfg then
        local parentSp=TDMapVoApi:getMapMainNode()
        self.time=bCfg.preparationTime
        -- self.timeLb=G_addLb(parentSp:getParent(), ccp(self.vo.sx,self.vo.sy), time, 30, {anchorCcp=ccp(0.5,0.5), childNum=100, opacity=isShowTime})
        self.bCfg=bCfg
        print("开始出兵倒计时....")

        local loadingProgress = CCProgressTimer:create(CCSprite:createWithSpriteFrameName("td_start1.png"));
        loadingProgress:setType(kCCProgressTimerTypeRadial);
        -- loadingProgress:setMidpoint(ccp(0,0));
        loadingProgress:setPercentage(100);
        loadingProgress:setAnchorPoint(ccp(0.5,0.5));
        loadingProgress:setPosition(self.vo.sx,self.vo.sy)
        parentSp:addChild(loadingProgress,50)

        local loadingBg = CCSprite:createWithSpriteFrameName("td_start2.png");
        loadingBg:setAnchorPoint(ccp(0.5,0.5));
        loadingBg:setPosition(self.vo.sx,self.vo.sy);
        parentSp:addChild(loadingBg,40);

        self.proImg=G_addSp(parentSp, ccp(self.vo.sx,self.vo.sy), "td_start3.png", {anchorCcp=ccp(0.5,0.5)})
        self.proImg2=loadingProgress
        self.proBkg=loadingBg
    end
end

function TDCell:tick()
end

function TDCell:checkProGress()
    local mapSp=TDMapSceneVoApi:getMapSp().clayer
    if mapSp and self.proBkg then
        local scale=TDMapSceneVoApi:getMapSp().sceneScale
        local curX=self.vo.sx*scale
        local curY=self.vo.sy*scale
        local mapx=G_getPx(mapSp)
        local mapy=G_getPy(mapSp)
        local lx=mapx*-1+34
        local ly=mapy*-1+34
        local rx=lx+G_SW-34*2
        local ry=ly+G_SH-34*2-50
        -- 如果在屏幕内，当前位置，否则跟着跑
        local isInScreen=curX>lx and curX<rx and curY>ly and curY<ry
        -- print("xxxx.....", isInScreen, curX, curY, "/", mapx, mapy, "/", lx, ly, ",", rx, ry)

        -- print("aaaaaaa....", isInScreen, scale)
        -- print("oldxy..", self.vo.sx, self.vo.sy)
        -- print("curX,y..", curX, curY)
        -- print("mapx,y..", mapx, mapy)
        -- print("rect..", lx, ly, ",", rx, ry)

        if isInScreen==true then
            self.proBkg:setPosition(ccp(self.vo.sx,self.vo.sy))
            self.proImg:setPosition(ccp(self.vo.sx,self.vo.sy))
            self.proImg2:setPosition(ccp(self.vo.sx,self.vo.sy))
        else
            curX=math.max(curX, lx)
            curX=math.min(curX, rx)

            curY=math.max(curY, ly)
            curY=math.min(curY, ry)

            -- print(".....a...", curX, curY)
            curX=curX*1/scale
            curY=curY*1/scale

            -- print(".....b...", curX, curY)

            self.proBkg:setPosition(ccp(curX,curY))
            self.proImg:setPosition(ccp(curX,curY))
            self.proImg2:setPosition(ccp(curX,curY))
        end
    end

end

function TDCell:fastTick(dt)
    self:checkProGress()
    -- 倒计时
    if self.proImg2 then
        self.time=self.time-dt
        if self.time<0 then
            self.proImg:removeFromParentAndCleanup(true)
            self.proImg=nil
            self.proImg2:removeFromParentAndCleanup(true)
            self.proImg2=nil
            self.proBkg:removeFromParentAndCleanup(true)
            self.proBkg=nil

            print("倒计时结束开始出兵....")
            if self.bCfg then
                self.makeIdx=1
                self.makeTime=0
                self.makeTimeTb=self.bCfg.intervalTime
                self.needTime=0
                self.monsterTb=self.bCfg.monsters
            end
        else
            self.proImg2:setPercentage(self.time/self.bCfg.preparationTime*100)
        end
    end

    if self.makeTime then
        self.makeTime=self.makeTime+dt
        local needTime=self.makeTimeTb[self.makeIdx]
        -- 按间隔出兵
        if self.makeIdx<=#self.monsterTb and self.makeTime>self.needTime then
            local parentSp=TDMapVoApi:getMapMainNode()
            local mCfg=TDMapSceneVoApi:getTdCfg().monsterList[self.monsterTb[self.makeIdx]]
            local posTb=ccp(self.vo.sx, self.vo.sy)
            local msp=TDMonsterVoApi:getMonster(mCfg, posTb, parentSp, self.pathTb, 10000-self.makeIdx)
            TDMapSceneVoApi:addMsp(msp)

            self.needTime=self.needTime+(self.makeTimeTb[self.makeIdx] or 0)
            self.makeIdx=self.makeIdx+1
        end
    end
end

function TDCell:isMakeOver()
    return self.proImg==nil and self.monsterTb and self.makeIdx and self.makeIdx>=#self.monsterTb
end

function TDCell:setPathTb(pathTb)
    self.pathTb=pathTb
end
-- 以上作为出生点-----


