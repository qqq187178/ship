
-- 营救行动 选择舰队界面
acYjxdEidterShipSmallDialog = smallDialog:new()

function acYjxdEidterShipSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}
	return nc
end

function acYjxdEidterShipSmallDialog:init(layerNum,callBack, locNum)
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
    if G_VisibleSize.height==960 and G_VisibleSize.width==640 then
        topBg:setPosition(ccp(G_VisibleSizeWidth /2 - 40 ,G_VisibleSizeHeight + 800))
    end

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
    local titleLb = GetTTFLabel(getlocal("ac_yjxd_my_ship"), 24)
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

end

function acYjxdEidterShipSmallDialog:eventHandler(handler,fn,idx,cel)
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
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    local status = acYjxdVoApi:getShipInformation(vo.ships[idx * 3 + i])
                    if status == 1 then
                        local nowShip = acYjxdVoApi:getShipInformationPost(self.locNum)
                        if  nowShip ~= vo.ships[idx * 3 + i] then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_ship_used"),28)
                        else
                            if self.callBack ~= nil then
                                self.callBack(vo.ships[idx * 3 + i] , self.locNum)
                            end
                            self:close()
                        end
                    else
                        if  vo.shipsNum[vo.ships[idx * 3 + i ]] <= 0 then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_ship_dead"),28)
                        else
                            if self.callBack ~= nil then
                                self.callBack(vo.ships[idx * 3 + i] , self.locNum)
                            end
                            self:close()
                        end
                    end
                end
             end
            local qualitysp = "ac_yjxd_quality_short_"..quality..".png"
            local bgsp = G_addBtn(cell, self.layerNum, ccp(posx, 85), "", qualitysp, qualitysp, selectcallBack,{anchorCcp=ccp(0.5,0.5),  tag = idx * 3 + i ,childNum=2,touchNum = 2})
            --G_addSp(cell, ccp(posx, 85), qualitysp, {anchorCcp=ccp(0.5, 0.5), callFun = selectcallBack})
            bgsp:setScale(0.9)

            local status = acYjxdVoApi:getShipInformation(vo.ships[idx * 3 + i])
            if status == 1 then
                G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 ), "ac_yjxd_ship_sels.png", {anchorCcp=ccp(0.5, 0.5)})
            end

            --去掉头
            local tid = tonumber(RemoveFirstChar(vo.ships[idx * 3 + i ]))
            local shipTb = tankCfg[tid]
            if vo.themeId == 1 then
                if tonumber(shipTb.type) == 1 then
                    G_addSp(bgsp, ccp(20 ,bgsp:getContentSize().height - 20), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
                end
            elseif vo.themeId == 2 then
                if tonumber(shipTb.type) == 2 then
                    G_addSp(bgsp, ccp(20 ,bgsp:getContentSize().height - 20), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
                end
            elseif vo.themeId == 3 then 
                if tonumber(shipTb.type) == 4 then
                    G_addSp(bgsp, ccp(20 ,bgsp:getContentSize().height - 20), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
                end
            elseif vo.themeId == 4 then
                if tonumber(shipTb.type) == 8 then
                    G_addSp(bgsp, ccp(20 ,bgsp:getContentSize().height - 20), "acYjxd_item3.png", {anchorCcp=ccp(0.5, 0.5), scale = 0.5})
                end                
            end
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

            local function itemInfoCallback()
                if self.tv and self.tv:getScrollEnable() == true and self.tv:getIsScrolled() == false then
                    require "luascript/script/game/scene/gamedialog/activityAndNote/acYjxdShipinfoDialog"
                    local shipKey = tonumber(RemoveFirstChar(vo.ships[idx * 3 + i]))
                    acYjxdShipinfoDialog:create(nil, shipKey, self.layerNum + 1,true)
                end
            end
            --信息按钮
            G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})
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

function acYjxdEidterShipSmallDialog:dispose()
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end