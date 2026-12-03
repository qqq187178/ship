--[[
	礼包列表
]]

local crazytankGiftListDialog = class("crazytankGiftListDialog", smallDialog:new() )

function crazytankGiftListDialog:dispose()
    G_rp("public/crazytank/crazytank_giftlist", 1)
    crazytankVoApi:removeShowedDialog(self)
	self = nil
end


function crazytankGiftListDialog:ctor(layerNum)
    crazytankVoApi:addShowedDialog(self)

    G_ap("public/crazytank/crazytank_giftlist", 1, true)

    self.isTouch=false
    self.isUseAmi=nil
    self.layerNum = layerNum 

    self.bgSize = CCSizeMake(546, 835)
    local titleStr = getlocal("crazytank_giftlist_title")
    local function closeCallBack()
        self:close()
    end

    self.bgLayer=G_CreateCrazytank_SmallDialog1(self.bgSize, {titleStr}, handler(self, self.close) , self.layerNum,{addBlackBg = true})
    self.dialogLayer=CCLayer:create()


    self:show()

    self.bgLayer:setPosition(getCenterPoint(self.dialogLayer))
    self.dialogLayer:addChild(self.bgLayer,2);
    self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.dialogLayer:setBSwallowsTouches(true);

    sceneGame:addChild(self.dialogLayer,self.layerNum)

    local giftRedTipTb = crazytankVoApi:isGiftListGetAward() or {}

    self.giftList = {}

    -- --超值礼包
    -- self.giftList[1] = {}
    -- self.giftList[1].pic = "crazytank_giftlist_normal.png"
    -- self.giftList[1].name = getlocal("warTale_lb22")
    -- self.giftList[1].callback = function() 
    --     local crazytankKey = activityVoApi:getCrazyTankXjlbKey()
    --     if crazytankKey then
    --         acCashGiftBagVoApi:setActiveKey(crazytankKey)
    --         local acVo =  activityVoApi:getActivityVo(crazytankKey)
    --         if acCashGiftBagVoApi:isCanEnter(false, acVo.type) then
    --             local openDialog = acCashGiftBagDialog:new(self.layerNum + 1, true)
    --             local acTitle = acCashGiftBagVoApi:getActiveTitle(acVo.type)
    --             local vd = openDialog:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),tabTb,nil,nil,acTitle,true,self.layerNum + 1,nil,nil,nil);
    --             sceneGame:addChild(vd, self.layerNum + 1 )

    --             closeCallBack() 
    --         else
    --             local tipStr = getlocal("activity_notstart")
    --             --飘字
    --             smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
    --                     tipStr, 28)                  
    --         end
    --     else
    --         local tipStr = getlocal("activity_notstart")
    --         --飘字
    --         smallDialog:showTipsDialog("PanelPopup.png", CCSizeMake(500, 400), CCRect(0, 0, 400, 350), CCRect(168, 86, 10, 10),
    --                 tipStr, 28)            
    --     end
    -- end

    --通关关卡战令
    self.giftList[1] = {}
    self.giftList[1].pic = "ac_openBox_gb_gk.png"
    self.giftList[1].name = getlocal("crazytank_giftlist_gk")
    self.giftList[1].callback = function() crazytankVoApi:openBattlePassSD(1,self.layerNum+1) closeCallBack() end

    --角色等级战令
    self.giftList[2] = {}
    self.giftList[2].pic = "ac_openBox_gb_role.png"
    self.giftList[2].name = getlocal("crazytank_giftlist_cz")
    self.giftList[2].callback = function() crazytankVoApi:openGrowUpDialog(self.layerNum + 1, 1) closeCallBack() end
    
    --宝箱等级战令
    self.giftList[3] = {}
    self.giftList[3].pic = "ac_openBox_gb_box.png"
    self.giftList[3].name = getlocal("crazytank_giftlist_sj")
    self.giftList[3].callback = function() crazytankVoApi:openGrowUpDialog(self.layerNum + 1, 2) closeCallBack() end
    
    -- --月卡
    -- self.giftList[4] = {}
    -- self.giftList[4].pic = "crazytank_giftlist_card.png"
    -- self.giftList[4].name = getlocal("crazytank_giftlist_yk")
    -- self.giftList[4].callback = function() crazytankVoApi:openMonthCardDialog(self.layerNum + 1) closeCallBack() end

    -- --终身卡 
    -- self.giftList[5] = {}
    -- self.giftList[5].pic = "crazytank_giftlist_lifelong.png" 
    -- self.giftList[5].name = getlocal("crazytank_giftlist_zs")
    -- self.giftList[5].callback = function() crazytankVoApi:openLifelongCardDialog(self.layerNum + 1) closeCallBack() end

    for i=1,3 do
        self.giftList[i].redTip = giftRedTipTb[i]
    end

    --国外没有对应货币购买 去掉超值礼包入口
    -- if not G_isZhCNorZhTW() and not G_isGermony() and not G_isCrazyna() then
    --     table.remove(self.giftList, 1)
    -- end
    local height = G_getH(self.bgLayer) - 64
    local tvSize = CCSizeMake(G_getW(self.bgLayer), height)
    local cellSize = CCSizeMake( G_getW(self.bgLayer),  152)
    --普通
	self.tv = G_createTableView(tvSize, SizeOfTable(self.giftList), cellSize, handler(self, self.tableCellAtIndex) )
    self.tv:setAnchorPoint(ccp(0, 0))
    self.tv:setPosition(0, 10)
    self.tv:setMaxDisToBottomOrTop(0)
    self.tv:setTableViewTouchPriority(-(self.layerNum - 1) * 20 - 4)
    self.bgLayer:addChild(self.tv)
end


function crazytankGiftListDialog:tableCellAtIndex(cell, cSize, idx, cellCount)
	local index = idx + 1
	local info = self.giftList[index]

    local cellBg = G_addScale9Sp2(cell, ccp(cSize.width * 0.5, cSize.height * 0.5) , "crazytank_newUIBg1.png", CCRect(4, 4, 1, 1),
     					CCSizeMake(cSize.width - 20, cSize.height), { opacity = 0, layerNum = self.layerNum, anchorCcp = Anchor.MiddleCenter, callFun = function()
					        if G_checkClickEnable() == false then
					            do return end
					        else
					            base.setWaitTime = G_getCurDeviceMillTime()
					        end
					        --PlayEffect(audioCfg.mouseClick)

                            if self.tv and self.tv:getIsScrolled() then return end
					        if info.callback then info.callback() end
    					end})

    G_addSp3(cell, ccp(cSize.width * 0.5, cSize.height * 0.5) , info.pic, {anchorCcp = ccp(0.5, 0.5)})

    G_addWrapLb2(cell, ccp(60, cSize.height * 0.5 + 30), info.name, 
            G_getLS(25,25), cSize.width ,{ zorder = 1, bold = true, fColor=nil})
    G_addWrapLb2(cell, ccp(60 + 1, cSize.height * 0.5 + 30 - 1), info.name, 
            G_getLS(25,25), cSize.width ,{ bold = true, fColor=G_ColorBlack})    

    if info.redTip then
        G_addSp3(cell, ccp(55, cSize.height * 0.5 + 45), "crazytank_redtip.png",{ anchorCcp = ccp(0.5, 0.5)})
    end
end






return crazytankGiftListDialog