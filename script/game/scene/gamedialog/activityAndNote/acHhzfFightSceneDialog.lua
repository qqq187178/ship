-- 幻海争锋战斗场景
acHhzfFightSceneDialog=commonDialog:new()

function acHhzfFightSceneDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.mapW=acHhzfFightVoApi.mapW --地图宽100格子
    self.mapH=acHhzfFightVoApi.mapH --地图高100格子
    self.cellW=acHhzfFightVoApi.cellW --格子大小
    self.cellH=acHhzfFightVoApi.cellH

    G_ap("public/acHhzf_mainUI")
    G_ap("public/acHhzf_fight")
    G_ap("public/acHhzf_mapCell")
    G_ap("public/sio/zjdmxFightUI")

    return nc
end

function acHhzfFightSceneDialog:dispose()
    if self.mapUIVo then
        self.mapUIVo:dispose()
    end
    if self.buildingVo then
        self.buildingVo:dispose()
    end
    if self.mapLineVo then
        self.mapLineVo:dispose()
    end
    if acHhzfVoApi:getFightVoApi() then
        acHhzfVoApi:getFightVoApi():dispose()
    end
    G_rp("public/acHhzf_mainUI")
    G_rp("public/acHhzf_fight")
    G_rp("public/acHhzf_mapCell")
    G_rp("public/sio/zjdmxFightUI")
end

--设置对话框里的tableView
function acHhzfFightSceneDialog:initTableView()
    self.panelLineBg:setVisible(false)
    self.titleLabel:setVisible(false)
    self.bgLayer:setOpacity(0)
    self.closeBtn:removeFromParentAndCleanup(true)
    self.closeBtn = nil

    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local fightVoApi = acHhzfVoApi:getFightVoApi()
    self.mapSize = CCSizeMake(self.mapW*self.cellW, self.mapH*self.cellH)

    self.fightScene = CCLayer:create()
    self.fightScene:setAnchorPoint(ccp(0, 0))
    self.fightScene:setPosition(0, 0)
    self.bgLayer:addChild(self.fightScene)

    self.clayer = CCLayer:create()
    self.clayer:setVisible(true)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler, false, -(self.layerNum - 1) * 20 - 2, false)
    self.clayer:setTouchPriority(-(self.layerNum - 1) * 20 - 2)
    self.clayer:setPosition(0, 0)
    self.fightScene:addChild(self.clayer)

    -- 移动层
    self.moveLayer=CCNode:create()
    self.fightScene:addChild(self.moveLayer, 1)
        
        -- 地图格子层
        self.cellLayer=CCSpriteBatchNode:create("public/acHhzf_mapCell.pvr.ccz")
        self.moveLayer:addChild(self.cellLayer, 1)

        -- 建筑层
        self.buildingLayer=CCNode:create()
        self.moveLayer:addChild(self.buildingLayer, 2)

        -- 行军线层
        self.lineLayer=CCNode:create()
        self.moveLayer:addChild(self.lineLayer, 3)

        -- 地图ui层 -随地图动
        self.mapUiLayer=CCNode:create()
        self.moveLayer:addChild(self.mapUiLayer, 4)

    -- ui层 -不随地图动
    self.uiLayer=CCNode:create()
    self.fightScene:addChild(self.uiLayer, 2)

    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapBuildingVo"
    self.buildingVo=acHhzfMapBuildingVo:new()

    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapCellVo"
    self.mapVo=acHhzfMapCellVo:new()
    self.mapVo:initMap(self.moveLayer, self.cellLayer, self.buildingLayer)
    self.buildingVo:initMap(self.mapVo, self.buildingLayer, self.layerNum, self.cellLayer, self.lineLayer)

    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapUIVo"
    self.mapUIVo=acHhzfMapUIVo:new()
    self.mapUIVo:initUI(self.uiLayer, self.layerNum)

    require "luascript/script/game/scene/gamedialog/activityAndNote/acHhzfMapLineVo"
    self.mapLineVo=acHhzfMapLineVo:new(self.lineLayer, self.layerNum, self.mapUIVo)

    fightVoApi:initData(self.mapVo, self.buildingVo, self.uiLayer, self.layerNum, self.mapUIVo, self.mapLineVo)
    self.mapLineVo:initLine()
    acHhzfVoApi:checkMove(vo.x, vo.y)

    -- self.maskSp = G_addScale9Sp(self.bgLayer, ccp(0, 0), "BlackAlphaBg.png", CCRect(9, 9, 2, 2), CCSizeMake(G_SW, G_SH), {anchorCcp=ccp(0,0), childNum=100, layerNum=self.layerNum+1, touchNum=10} )
    -- self.maskLb = G_addLb(self.maskSp, ccp(G_SW*0.5, G_SH*0.5), getlocal("ac_hhzf_map_fight_mask_desc1"), G_getLS(25,20), {anchorCcp=ccp(0.5,0.5), fColor=G_ColorRed})
    self:tick()
end

-- 点击地图
function acHhzfFightSceneDialog:clkCell(pos)
    local xIdx = math.ceil((pos.x-G_getPx(self.moveLayer))/self.cellW)
    local yIdx = math.ceil((pos.y-G_getPy(self.moveLayer))/self.cellH)
    print("clk....", xIdx, yIdx)
    self.buildingVo:clkFun(xIdx, yIdx)
end

function acHhzfFightSceneDialog:focus(x,y)
    self.mapVo:checkMove(G_SW*0.5-x, G_SH*0.5-y, true)
end

function acHhzfFightSceneDialog:fastTick(dt)
    if self.mapVo then
        self.mapVo:fastTick(dt)
    end
    if self.mapLineVo then
        self.mapLineVo:fastTick(dt)
    end
end

function acHhzfFightSceneDialog:tick()
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    if base.serverTime<vo.ast+cfg.bulidUnlockTime then
        if self.wcbhzSp==nil then
            -- 王城保护罩
            local pos = ccp(self.mapW*self.cellW*0.5-self.cellW, self.mapH*self.cellH*0.5-self.cellH)
            self.wcbhzSp=G_addSp(self.cellLayer, pos, "ac_hhzf_map_protect.png", {anchorCcp=ccp(0.5, 0.5), childNum=20, scale=2})
        end
    elseif self.wcbhzSp then
        self.wcbhzSp:removeFromParentAndCleanup(true)
        self.wcbhzSp = nil
    end

    if self.mapUIVo then
        self.mapUIVo:tick()
    end

    if self.buildingVo then
        self.buildingVo:tick()
    end

    if self.mapLineVo then
        self.mapLineVo:tick()
    end

    acHhzfVoApi:fightVoApiTick()

    local fightState = acHhzfVoApi:curFightState()
    if fightState==2 then --距离战斗开始
        local timeNum = G_formatActiveDate(vo.ast - base.serverTime)
        -- self.maskLb:setString(getlocal("ac_hhzf_map_fight_mask_desc1", {timeNum}))
    -- elseif self.maskSp then
    --     self.maskLb:removeFromParentAndCleanup(true)
    --     self.maskLb = nil
    --     self.maskSp:removeFromParentAndCleanup(true)
    --     self.maskSp = nil
    end
end

function acHhzfFightSceneDialog:touchEvent(fn,x,y,touch)
    if fn=="began" then
        if self.touchEnable==false then
            return 0
        end
        self.oldPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        return 1
    elseif fn=="moved" then
        if self.touchEnable==false then
            do return end
        end
        local curPos=CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        local moveDisPos=ccpSub(curPos,self.oldPos)
        if (math.abs(moveDisPos.y)+math.abs(moveDisPos.x))<3 then
            do return end
        end
        local tmpPos=ccpAdd(G_getP(self.moveLayer),moveDisPos)
        self.mapVo:checkMove(tmpPos.x, tmpPos.y)
        self.oldPos=curPos
        self.isMoving=true
    elseif fn=="ended" then
        if self.touchEnable==false then
            do return end
        end
        if self.isMoving==true then
            self.isMoving=false
            self.mapVo:checkMove(G_getPx(self.moveLayer), G_getPy(self.moveLayer), true)
        else
            self:clkCell(self.oldPos)
        end
    end
end







