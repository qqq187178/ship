acJnttCzDialog = smallDialog:new()

function acJnttCzDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acJnttCzDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg2.png", CCRect(268, 50, 1, 1),function()end)
    self.dialogLayer=CCLayer:create()
	self.bgLayer=dialogBg
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    self.bgSize=dialogSize
	self.bgLayer:setContentSize(self.bgSize)

    self.isTouch = true
    local function touchDialog()
        if self.isTouch~=nil then
            PlayEffect(audioCfg.mouseClick)
            self:close()
        end
    end
    local touchDialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg:setTouchPriority(-(self.layerNum-1)*20-1)
    local rect=CCSizeMake(640,G_VisibleSizeHeight)
    touchDialogBg:setContentSize(rect)
    touchDialogBg:setOpacity(180)
    touchDialogBg:setPosition(ccp(0,0))
    self.dialogLayer:addChild(touchDialogBg,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-45),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1)})

    local titleLb = GetTTFLabelWrap(getlocal("ac_jntt_bxsj"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_common_close.png","ac_common_close_down.png","ac_common_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width,self.bgSize.height))
    dialogBg:addChild(closeBtn)

    
    self.jt = G_addSp(self.bgLayer,ccp(260,420),"ac_jntt_v8_jt.png",{anchorCcp=ccp(0.5,0.5)})
    self.sj = G_addWrapLb(self.bgLayer,ccp(260,380),getlocal("ac_jntt_v8_sj"),G_getLS(20,16),100,{anchorCcp=ccp(0.5,0.5)})
    self.sj:setColor(ccc3(243,209,92))
    self.zjt = G_addSp(self.bgLayer,ccp(120,350),"ac_jntt_v8_tkjt.png",{anchorCcp=ccp(0.5,0.5)})
    self.yjt = G_addSp(self.bgLayer,ccp(430,350),"ac_jntt_v8_tkjt.png",{anchorCcp=ccp(0.5,0.5)})

    self.acRewardDi1 = G_addScale9Sp(self.bgLayer,ccp(136,290),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(252,80),{anchorCcp=ccp(0.5,0.5)})
    self.acRewardDi2 = G_addScale9Sp(self.bgLayer,ccp(398,290),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(252,80),{anchorCcp=ccp(0.5,0.5)})

    local vo = acJnttVoApi:getAcVo()
    local cfg = vo.acCfg
    local reward1 = FormatItem(cfg.boxReward,nil,true)
    local reward2 = FormatItem(cfg.boxReward2,nil,true)

    if vo.buyed and vo.buyed == true then
        self.boxSp1 = G_addSp(self.bgLayer,ccp(100,400),"ac_jntt_v8_box1a.png",{anchorCcp=ccp(0.5,0.5)})
        self.boxSp2 = G_addSp(self.bgLayer,ccp(400,400),"ac_jntt_v8_box2.png",{anchorCcp=ccp(0.5,0.5)})
    else
        self.boxSp1 = G_addSp(self.bgLayer,ccp(100,400),"ac_jntt_v8_box1.png",{anchorCcp=ccp(0.5,0.5)})
        self.boxSp2 = G_addSp(self.bgLayer,ccp(400,400),"ac_jntt_v8_box2a.png",{anchorCcp=ccp(0.5,0.5)})
    end

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(#reward1 * 75,65)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local firstPosX = 37.5
            for k,v in pairs(reward1) do
                local icon = G_getItemIcon(v,65,true,self.layerNum+1,nil,nil,nil,nil,nil,true,65)
                icon:setPosition(ccp(firstPosX+75*(k-1),65*0.5))
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(icon)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local hd1 = LuaEventHandler:createHandler(cb1)
    self.rewardList1 = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(240,100),nil)

    local cb2 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(#reward1 * 75,65)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local firstPosX = 37.5
            for k,v in pairs(reward2) do
                local icon = G_getItemIcon(v,65,true,self.layerNum+1,nil,nil,nil,nil,nil,true,65)
                icon:setPosition(ccp(firstPosX+75*(k-1),65*0.5))
                icon:setTouchPriority(-(self.layerNum-1)*20-3)
                cell:addChild(icon)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local hd2 = LuaEventHandler:createHandler(cb2)
    self.rewardList2 = LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(240,100),nil)

    self.rewardList1:setAnchorPoint(ccp(0,0.5))
    self.rewardList1:setPosition(16,225)
    self.rewardList1:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.rewardList1,5)
    self.rewardList2:setAnchorPoint(ccp(0,0.5))
    self.rewardList2:setPosition(280,225)
    self.rewardList2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.rewardList2,5)

    self.infoBg = G_addScale9Sp(self.bgLayer,ccp(270,160),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,150),{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(270,220),"newUI_bkg4.png",{anchorCcp=ccp(0.5,0.5)})
    self.infoTitle = G_addWrapLb(self.bgLayer,ccp(330,220),getlocal("ac_jntt_bxsj_title"),G_getLS(20,16),200,{anchorCcp = ccp(0.5,0.5)})
    local infoStr = getlocal("ac_jntt_bxsj_info")
    if vo and vo.acCfg and vo.acCfg.version == 9 then
        infoStr = getlocal("ac_jntt_bxsj_info_v9")
    end
    if vo and vo.acCfg and vo.acCfg.version >= 10 then
        local commonPropName = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_name_p1")
        local upPropName = getlocal("ac_jntt_v"..vo.acCfg.version.."_item_name_p2")
        infoStr = getlocal("ac_jntt_bxsj_info_v13", {commonPropName, upPropName, upPropName})
    end
    self.infoContent = G_addWrapLb(self.bgLayer,ccp(10,200),infoStr,G_getLS(20,16),524,{anchorCcp = ccp(0,1)})

    local buy = function()
        local parStr=(zgmatchCfg.jntt+self:getPayData(true)-1)
        if G_curPlatName()=="0" then
            ------- 直购测试接口 --------
            -- local function callBack()
            --     G_closeAllCommonDialog()
            -- end
            -- acJnttVoApi:zgTest(parStr, callBack)
            ----- 直购测试接口 --------
        else
            local six=self:getPayData(true)
            G_gotoPay(six,parStr,self.layerNum)
            -- if vo and vo.acCfg and vo.acCfg.country == 2 then
            --     vipVoApi:gotoRecharge_forZeroPay(six, parStr)
            -- else
            --     G_goZeroPay(six,parStr,self.layerNum)
            -- end
            self:close()
            G_closeAllCommonDialog()
        end
    end

    -- local RMBTb = vipVoApi:gotoRecharge_forZeroPay(nil, nil,true)
    -- local moneyNum=RMBTb[vo.acCfg.chargeSection].rmb
    -- if self.pIsG == true then
    --     moneyNum=G_getMoney_new(vo.acCfg.chargeSection)
    -- end
    local moneyNum,mType = G_getMoneyName(self:getPayData(true))
    self.upgradeBtn,self.menu,self.btnLb = G_addBtn(self.bgLayer,self.layerNum+1,ccp(270,50),getlocal("ac_dybjj_lb1",{moneyNum,mType}),"newUI_btn1.png","newUI_btn1.png",buy,{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.buyed and vo.buyed == true then
        self.upgradeBtn:setEnabled(false)
        self.btnLb:setString(getlocal("ac_jntt_bxsj_ysj"))
    end
    local vipPic = G_addSp(self.bgLayer, ccp(400,50), "vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    local vipNum = G_addLb(self.bgLayer, ccp(450,50),""..cfg.vipPoint,18,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function acJnttCzDialog:getPayData(useDiscount)
    local vo=acJnttVoApi:getAcVo()
    local cfg=vo.acCfg
    local payIdx=cfg.chargeSection
    return payIdx
end