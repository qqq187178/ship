acHhzfSmallMapSD = smallDialog:new()

function acHhzfSmallMapSD:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}

    self.thisW=540
    self.thisH=650
	return nc
end

function acHhzfSmallMapSD:dispose()
    self = nil
end

function acHhzfSmallMapSD:init(layerNum)
    local vo = acHhzfVoApi:getAcVo()
    local cfg = acHhzfVoApi:getCfg()
    local fightVoApi = acHhzfVoApi:getFightVoApi()
    self.layerNum = layerNum
    self.lw = fightVoApi.mapW --宽多少格子
    self.lh = fightVoApi.mapH
    self.cw = fightVoApi.cellW
    self.ch = fightVoApi.cellH

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(self.thisW, self.thisH)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 1)
    local rect = CCSizeMake(640, G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(touchDialogBg, 1);
    sceneGame:addChild(self.dialogLayer, layerNum)
    self.dialogLayer:setPosition(ccp(0, 0))
    self.dialogLayer:addChild(self.bgLayer, 2);
    self.dialogLayer:setTouchPriority(-(layerNum - 1) * 20 - 1)

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",touchLuaSpr,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-6)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width - 20,self.bgSize.height - 10))
    dialogBg:addChild(closeBtn)
    
    G_addLb(self.bgLayer, ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25), getlocal("ac_hhzf_fight_small_map_title"), 24, {anchorCcp=ccp(0.5, 0.5)})
   
    self.clayer = CCLayer:create()
    self.clayer:setVisible(true)
    self.clayer:setTouchEnabled(true)
    local function tmpHandler(...)
        return self:touchEvent(...)
    end
    self.clayer:registerScriptTouchHandler(tmpHandler, false, -(self.layerNum - 1) * 20 - 4, false)
    self.clayer:setTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(self.clayer)

    local mapBkg = G_addSp(self.clayer, ccp(0, 0), "ac_hhzf_fight_map_small_bkg1.png", {anchorCcp=ccp(0,0)})
    self.mapBkg = mapBkg
    -- 小地图尺寸
    local smallW = G_getW(self.mapBkg)
    local smallH = G_getH(self.mapBkg)
    -- 大地图尺寸
    local bigW = self.lw * self.cw
    local bigH = self.lh * self.ch
    -- 区域2坐标，大小
    local posList2 = cfg.posList[1]
    local p2x = (posList2[1]+0.5)*self.cw/bigW*smallW
    local p2y = (self.lh-posList2[2]-1)*self.ch/bigH*smallH
    local p2w = (posList2[3]+0.5)*self.cw/bigW*smallW - p2x
    local p2h = p2y - (self.lh-posList2[4])*self.ch/bigH*smallH
    G_addScale9Sp(mapBkg, ccp(p2x, p2y), "ac_hhzf_fight_map_small_bkg2.png", CCRect(50, 50, 1, 1), CCSizeMake(p2w, p2h), {anchorCcp=ccp(0,1), childNum=1.2})
    -- 区域3坐标，大小
    local posList3 = cfg.posList[2]
    local p3x = (posList3[1]+0.5)*self.cw/bigW*smallW
    local p3y = (self.lh-posList3[2]-1)*self.ch/bigH*smallH
    local p3w = (posList3[3]+0.5)*self.cw/bigW*smallW - p3x
    local p3h = p3y - (self.lh-posList3[4])*self.ch/bigH*smallH
    G_addScale9Sp(mapBkg, ccp(p3x, p3y), "ac_hhzf_fight_map_small_bkg3.png", CCRect(22, 23, 1, 1), CCSizeMake(p3w, p3h), {anchorCcp=ccp(0,1), childNum=1.3})

    G_addSp(mapBkg, G_getC(mapBkg), "ac_hhzf_fight_map_small_icon5.png", {anchorCcp=ccp(0.5,0.5), childNum=1.3})
    self.clayer:setContentSize(CCSizeMake(G_getW(mapBkg), G_getH(mapBkg)))
    self.clayer:setPosition((self.thisW-G_getW(mapBkg))*0.5, self.thisH-50-G_getH(mapBkg))
    -- self.clayer:setAnchorPoint(ccp(0.5, 1))
    self.touchSX = (G_SW-self.thisW)*0.5 + G_getPx(self.clayer)
    self.touchSY = (G_SH-self.thisH)*0.5 + G_getPy(self.clayer)

    local sy = 100
    local posTb = {ccp(20, sy), ccp(200, sy), ccp(380, sy), ccp(20, sy-50), ccp(200, sy-50)}
    for i=1,5 do
        local iconSp1 = G_addSp(self.bgLayer, posTb[i], "ac_hhzf_fight_map_small_icon"..i..".png", {anchorCcp=ccp(0,0.5)})
        local lb1 = G_addLb(self.bgLayer, ccp(G_getPx(iconSp1)+G_getW(iconSp1)+5, G_getPy(iconSp1)), getlocal("ac_hhzf_fight_small_map"..i), 20, {anchorCcp=ccp(0, 0.5)})
    end
    
    self.touchPanel = G_addScale9Sp(mapBkg, ccp(0, 0), "ac_hhzf_panel_bkg.png", CCRect(100, 50, 1, 1), CCSizeMake(208, 120), {anchorCcp=ccp(0.5,0.5), childNum=5})
    self.touchPanel:setVisible(false)
    local tw = G_getW(self.touchPanel)
    local th = G_getH(self.touchPanel)
    self.nameLb = G_addWrapLb(self.touchPanel, ccp(0, th-22), getlocal("ac_hhzf_fight_small_map_name",{1}), G_getLS(20,18), tw, {anchorCcp=ccp(0, 0.5),lbType="center"})
    self.posLb = G_addLb(self.touchPanel, ccp(tw*0.5, th-55), getlocal("ac_hhzf_fight_small_map_pos", {0,0}), 20, {anchorCcp=ccp(0.5, 0.5)})
    local function gotoFun()
        self:close()
        acHhzfVoApi:checkMove(self.pIdX, self.pIdY)
    end
    G_addBtn(self.touchPanel, self.layerNum+1, ccp(tw*0.5, 10), getlocal("activity_heartOfIron_goto"), "newUI_btn5.png", "newUI_btn5.png", gotoFun, {anchorCcp=ccp(0.5,0), touchNum=3, scale=0.8})
    self.clkSp = G_addSp(self.clayer, ccp(0, 0), "ac_hhzf_fight_my_pos.png", {anchorCcp=ccp(0.5,0), opacity=0, childNum=5})
    if vo.x and vo.y then
        G_addSp(mapBkg, ccp(vo.x*self.cw/bigW*smallW, vo.y*self.ch/bigH*smallH), "ac_hhzf_fight_map_small_icon4.png", {anchorCcp=ccp(0.5,0.5), childNum=2})
    end
end

function acHhzfSmallMapSD:touchEvent(fn,x,y,touch)
    if fn=="began" then
        local cfg = acHhzfVoApi:getCfg()
        -- 小地图尺寸
        local smallW = G_getW(self.mapBkg)
        local smallH = G_getH(self.mapBkg)
        -- 大地图尺寸
        local bigW = self.lw * self.cw
        local bigH = self.lh * self.ch
        -- 点击的全局坐标
        local pos1 = CCDirector:sharedDirector():convertToGL(touch:getLocationInView())
        -- 点击的地图位置坐标
        local tx = math.max(pos1.x - self.touchSX, 0)
        local ty = math.max(pos1.y - self.touchSY, 0)
        -- 点击的处于大地图的位置
        local px = tx/smallW*bigW
        local py = ty/smallH*bigH
        local pIdX = math.ceil(px/self.cw)
        local pIdY = math.ceil(py/self.ch)
        -- 计算区域位置
        local qyNum = 1
        local posList2 = cfg.posList[1]
        local posList3 = cfg.posList[2]
        -- 是否在1级区域内
        if pIdX>0 and pIdY<self.lh and pIdX<self.lw and pIdY>0 then
            -- 是否在2级区域内
            if pIdX>posList2[1] and pIdY<(self.lh-posList2[2]) and pIdX<posList2[3] and pIdY>(self.lh-posList2[4]) then
                qyNum = 2
                -- 是否在3级区域内
                if pIdX>posList3[1] and pIdY<(self.lh-posList3[2]) and pIdX<posList3[3] and pIdY>(self.lh-posList3[4]) then
                    qyNum = 3
                end
            end
        else
            return 1
        end
        self.touchPanel:setVisible(true)
        self.nameLb:setString(getlocal("ac_hhzf_fight_small_map_name",{qyNum}))
        self.posLb:setString(getlocal("ac_hhzf_fight_small_map_pos",{pIdX, pIdY}))
        self.pIdX = pIdX
        self.pIdY = pIdY
        self.clkSp:setOpacity(255)
        self.clkSp:setPosition(tx, ty)

        local infoW = G_getW(self.touchPanel)
        local infoH = G_getH(self.touchPanel)
        local ax, ay
        if tx + infoW < smallW then
            ax = 0
        else
            ax = 1
        end

        if ty + infoH < smallH then
            ay = 0
        else
            ay = 1
        end
        self.touchPanel:setPosition(tx, ty)
        self.touchPanel:setAnchorPoint(ccp(ax, ay))

        return 1
    elseif fn=="moved" then
    elseif fn=="ended" then
    end
end



