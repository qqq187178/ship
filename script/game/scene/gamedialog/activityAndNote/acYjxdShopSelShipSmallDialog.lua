
-- 营救行动 商店选船界面
acYjxdShopSelShipSmallDialog = smallDialog:new()

function acYjxdShopSelShipSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.selseBgs = {}
    self.selectShip = nil
	return nc
end

function acYjxdShopSelShipSmallDialog:init(layerNum,callBack, locNum)
    self.layerNum = layerNum
    self.callBack = callBack
    self.locNum = locNum
    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1), function()end)
    self.dialogLayer = CCLayer:create()
    dialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
    self.dialogLayer:setBSwallowsTouches(true);
    self.bgLayer = dialogBg
    self.bgSize = CCSizeMake(550, 750)
    self.bgLayer:setContentSize(self.bgSize)
    self:show()
    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    
    -- 背景遮罩
    local function touchLuaSpr()
        self:close()
    end

    local topBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
	topBg:setTouchPriority(-(layerNum-1)*20-6)
	local rect=CCSizeMake(G_VisibleSizeWidth,120)
	topBg:setContentSize(rect)
	topBg:setOpacity(0)
	topBg:setPosition(ccp(G_VisibleSizeWidth /2 - 40 ,G_VisibleSizeHeight - 330))
	dialogBg:addChild(topBg)

    local bottomBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchLuaSpr)
	bottomBg:setTouchPriority(-(self.layerNum-1)*20-6)
	local rect=CCSizeMake(G_VisibleSizeWidth,420)
	bottomBg:setContentSize(rect)
	bottomBg:setOpacity(0)
	bottomBg:setPosition(ccp(G_VisibleSizeWidth /2 - 40 ,-200))
	dialogBg:addChild(bottomBg)

    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png", CCRect(10, 10, 1, 1), touchLuaSpr);
    touchDialogBg:setTouchPriority(-(layerNum - 1) * 20 - 2)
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
    
    --------------------------------------------------
    local titleLb = GetTTFLabel(getlocal("ac_yjxd_reward_title"), 24)
    titleLb:setAnchorPoint(ccp(0.5, 0.5))
    self.bgLayer:addChild(titleLb)
    titleLb:setPosition(ccp(self.bgLayer:getContentSize().width / 2, self.bgLayer:getContentSize().height - 25))

    local vo=acYjxdVoApi:getAcVo()

    local function tvCallBack(...)
        return self:eventHandler(...)
    end
    local hd = LuaEventHandler:createHandler(tvCallBack)
    self.tv = LuaCCTableView:createWithEventHandler(hd,CCSizeMake(540, 600),nil)
    self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-3)
    self.tv:setPosition(ccp(5,100))
    self.bgLayer:addChild(self.tv,5)

    local function selCallback()
        local vo = acYjxdVoApi:getAcVo()
        local cfg = vo.acCfg
        local rds = FormatItem(cfg.itemList.yjxd_p5.shopPropNums, true ,true)
        if self.selectShip == nil then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_must_select_ship"),28)
        end
        local function sureCallBack()
            if self.callBack ~= nil and self.selectShip ~= nil then
                self.callBack(self.selectShip)
            end
            self:close()
        end   
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureCallBack,getlocal("dialog_title_prompt"),getlocal("ac_yjxd_sure_tobuy",{rds[1].num}),nil,self.layerNum+1)
    end
    G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgLayer:getContentSize().width/2, 60), getlocal("confirm"), "ac_yjxd_btn_yn.png", "ac_yjxd_btn_yn.png", selCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,touchNum = 2})

end

function acYjxdShopSelShipSmallDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(vo.ships)/3)
    elseif fn=="tableCellSizeForIndex" then
        return  CCSizeMake(540, 170)
    elseif fn=="tableCellAtIndex" then

        local cell=CCTableViewCell:new()
        cell:autorelease()
        for i = 1 , 3 do
            if i == 1 or i == 4 then
                posx = 90
            elseif i == 2 or i == 5 then
                posx =  270
            else
                posx = 450
            end
            if  idx *3  +i > SizeOfTable(vo.ships) then
                break
            end
            
            local quality = cfg.npcTroopList[vo.ships[idx * 3 + i ]].quality
            local function selectcallBack(tag)

                if vo.boatskin[vo.ships[tag]] ~= nil then
                    smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_ship_hasSkin"),28)
                else
                    self.selectShip = vo.ships[tag]
                    for k ,v in pairs(self.selseBgs)  do
                        if  k == tag then
                            v:setVisible(true)
                        else 
                            v:setVisible(false)
                        end
                    end
                end
            end
            local qualitysp = "ac_yjxd_quality_short_"..quality..".png"
            local bgsp = G_addBtn(cell, self.layerNum, ccp(posx, 85), "", qualitysp, qualitysp, selectcallBack,{anchorCcp=ccp(0.5,0.5),  tag = idx * 3 + i ,childNum=2,touchNum = 2})
            --G_addSp(cell, ccp(posx, 85), qualitysp, {anchorCcp=ccp(0.5, 0.5), callFun = selectcallBack})
            bgsp:setScale(0.9)
            local selestBg = G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 ), "ac_yjxd_ship_sels.png", {anchorCcp=ccp(0.5, 0.5)})
            self.selseBgs[idx * 3 + i ] = selestBg
            selestBg:setVisible(false)
            --去掉头
            local tid = tonumber(RemoveFirstChar(vo.ships[idx * 3 + i ]))
            local shipTb = tankCfg[tid]
            --读取配置
            tid = GetTankOrderByTankId(tid)

            local shipsp
            if vo.boatskin[vo.ships[idx * 3 + i ]] == nil then
                local path = "boatImage/pressedPkg/newBoat/boat"..tid.."Image"
                G_ap(path, 1)
                shipsp = tankVoApi:getFleetPicSp(vo.ships[idx * 3 + i ], nil, 3, nil, nil, true)
            else
                boatSkinVoApi:loadInfoSkinPlist(vo.ships[idx * 3 + i ])
                local shipspstr = boatSkinVoApi:getFleetPicWithSkin(3,vo.ships[idx * 3 + i ],vo.boatskin[vo.ships[idx * 3 + i ]])
                shipsp = CCSprite:createWithSpriteFrameName(shipspstr)
            end
            bgsp:addChild(shipsp)
            shipsp:setScale(0.4)
            shipsp:setPosition(ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10))

            local shipname = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(shipTb.name), G_getLS(20,16), 180, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            --- 添加剩余船量展示
            local proBg1 = G_addSp(bgsp, ccp(30, 50), "ac_yjxd_ship_probg.png", {anchorCcp=ccp(0, 0.5)})        
            local pro1 = G_addSp(bgsp, ccp(30, 50), "ac_yjxd_ship_pror.png", {anchorCcp=ccp(0, 0.5)})
            local scale1 =  vo.shipsNum[vo.ships[idx * 3 + i ]] /vo.themeInfo.troopnums
            pro1:setScaleX(scale1)  
            local numstr =  vo.shipsNum[vo.ships[idx * 3 + i ]].."/"..vo.themeInfo.troopnums
            G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width - 10, 70), numstr, G_getLS(22,18), 200, {anchorCcp=ccp(1, 0.5), lbType="right"})
       
        end
                
        return cell
    elseif fn=="ccTouchBegan" then
        isMoved=false
        return true
    elseif fn=="ccTouchMoved" then
        isMoved=true
    elseif fn=="ccTouchEnded"  then
    end
end

function acYjxdShopSelShipSmallDialog:dispose()
    for k,v in pairs(self.selseBgs) do
        self.selseBgs[k] = nil
    end
    self.selseBgs = nil
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end