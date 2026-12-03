
-- 营救行动 选择英雄界面
acYjxdEidterHeroSmallDialog = smallDialog:new()

function acYjxdEidterHeroSmallDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	nc.dialogLayer = nil
    self.allTabs = {}
	return nc
end

function acYjxdEidterHeroSmallDialog:init(layerNum,callBack, locNum)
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
    local titleLb = GetTTFLabel(getlocal("ac_yjxd_my_hero"), 24)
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

function acYjxdEidterHeroSmallDialog:eventHandler(handler,fn,idx,cel)
    local vo = acYjxdVoApi:getAcVo()
    local cfg = vo.acCfg
    if fn=="numberOfCellsInTableView" then
        return math.ceil(SizeOfTable(vo.hero)/3)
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
            if  idx *3  +i > SizeOfTable(vo.hero) then
                break
            end
            
            local quality = cfg.heroList[vo.hero[idx * 3 + i ]].quality
            local function selectcallBack(tag)
                if self.tv and self.tv:getScrollEnable()==true and self.tv:getIsScrolled()==false then
                    local status = acYjxdVoApi:getHeroInformation(vo.hero[idx * 3 + i ])
                    local heroId = vo.hero[idx * 3 + i]
                    if status == 1 then
                        local nowHero = acYjxdVoApi:getHeroInformationPost(self.locNum)
                        if  nowShip ~= vo.hero[idx * 3 + i ] then
                            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_yjxd_hero_used"),28)
                        else
                            if self.callBack ~= nil then
                                self.callBack(heroId , self.locNum)
                            end
                            self:close()
                        end
                    else
                        if self.callBack ~= nil then
                            self.callBack(heroId, self.locNum)
                        end
                        self:close()
                    end
                end
             end
            local qualitysp = "ac_yjxd_quality_short_"..quality..".png"
            local bgsp = G_addBtn(cell, self.layerNum, ccp(posx, 85), "", qualitysp, qualitysp, selectcallBack,{anchorCcp=ccp(0.5,0.5),  tag = idx * 3 + i ,childNum=2,touchNum = 2})
            bgsp:setScale(0.9)

            local status = acYjxdVoApi:getHeroInformation(vo.hero[idx * 3 + i])
            if status == 1 then
                G_addSp(bgsp, ccp(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 ), "ac_yjxd_ship_sels.png", {anchorCcp=ccp(0.5, 0.5)})
            end

            --去掉头
            local iconSp = heroVoApi:getHeroIcon(cfg.heroList[vo.hero[idx * 3 + i ]].hero) 
            bgsp:addChild(iconSp)
            iconSp:setScale(0.6)
            iconSp:setPosition(bgsp:getContentSize().width/2, bgsp:getContentSize().height/2 + 10)
            local heroname = G_addWrapLb(bgsp, ccp(bgsp:getContentSize().width/2, 20), getlocal(heroVoApi:getHeroName(cfg.heroList[vo.hero[idx * 3 + i ]].hero)), G_getLS(22,18), 170, {anchorCcp=ccp(0.5, 0.5), lbType="center"})

            local function itemInfoCallback()
                local heroVo = acYjxdVoApi:getHeroVoForBest(cfg.heroList[vo.hero[idx * 3 + i ]].hero)
                acYjxdVoApi:showHeroInfoDialog("PanelPopup.png",CCSizeMake(600,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),nil,true,true,self.layerNum+1,heroVo)
            end
            --信息按钮
            G_addBtn(bgsp, self.layerNum, ccp(bgsp:getContentSize().width - 20 ,bgsp:getContentSize().height - 20), "", "new_info_btn.png", "new_info_btn_down.png", itemInfoCallback, {anchorCcp=ccp(0.5,0.5), childNum=2,tag = i, touchNum = 2})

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

function acYjxdEidterHeroSmallDialog:dispose()
    if self.dialogLayer ~= nil  and tolua.cast(self.dialogLayer,"CCLayer") then
		self.dialogLayer:removeFromParentAndCleanup(true)
		self.dialogLayer=nil
	end
	self = nil
end