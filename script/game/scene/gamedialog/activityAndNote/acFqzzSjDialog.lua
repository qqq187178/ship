acFqzzSjDialog = smallDialog:new()

function acFqzzSjDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acFqzzSjDialog:init(layerNum, dialogSize, acDialog)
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

    local titleLb = GetTTFLabelWrap(getlocal("ac_fqzz_bxsj"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    
    self.jt = G_addSp(self.bgLayer,ccp(260,500),"ac_fqzz_sjjt.png",{anchorCcp=ccp(0.5,0.5)})
    self.sj = G_addWrapLb(self.bgLayer,ccp(260,460),getlocal("ac_fqzz_sj"),G_getLS(20,16),100,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    self.sj:setColor(ccc3(243,209,92))
    self.zjt = G_addSp(self.bgLayer,ccp(120,430),"ac_fqzz_sjbxjt.png",{anchorCcp=ccp(0.5,0.5)})
    self.yjt = G_addSp(self.bgLayer,ccp(430,430),"ac_fqzz_sjbxjt.png",{anchorCcp=ccp(0.5,0.5)})

   

    local vo = acFqzzVoApi:getAcVo()
    local cfg = vo.acCfg
    local reward1 = FormatItem(cfg.giftList[acDialog.curBox].r1,nil,true)
    local reward2 = FormatItem(cfg.giftList[acDialog.curBox].r2,nil,true) 
    self.acRewardDi1 = G_addScale9Sp(self.bgLayer,ccp(136,370),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(251,87),{anchorCcp=ccp(0.5,0.5)})
    self.acRewardDi1_1 = G_addSp(self.bgLayer,ccp(136,370),"ac_fqzz_sjk.png",{anchorCcp=ccp(0.5,0.5)})
    self.acRewardDi2 = G_addScale9Sp(self.bgLayer,ccp(398,370),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(251,87),{anchorCcp=ccp(0.5,0.5)})
    self.acRewardDi2_1 = G_addSp(self.bgLayer,ccp(398,370),"ac_fqzz_sjk.png",{anchorCcp=ccp(0.5,0.5)})
    if vo and vo.upgraded and vo.upgraded[acDialog.curBox] == 1 then
        self.acRewardDi1:setVisible(true)
        self.acRewardDi1_1:setVisible(false)
        self.acRewardDi2:setVisible(false)
        self.acRewardDi2_1:setVisible(true)
    else
        self.acRewardDi1:setVisible(false)
        self.acRewardDi1_1:setVisible(true)
        self.acRewardDi2:setVisible(true)
        self.acRewardDi2_1:setVisible(false)
    end

    local sp1Str = "ac_fqzz_box"..acDialog.curBox..".png"
    local sp2Str = "ac_fqzz_box"..acDialog.curBox.."_1.png"
    if cfg.version == 2 then
        sp1Str = "ac_fqzz_box"..acDialog.curBox..".png"
        sp2Str = "ac_fqzz_box"..acDialog.curBox.."_1.png"
    end

    self.boxSp1 = G_addSp(self.bgLayer,ccp(120,500),sp1Str,{anchorCcp=ccp(0.5,0.5)})
    self.boxSp2 = G_addSp(self.bgLayer,ccp(420,500),sp2Str,{anchorCcp=ccp(0.5,0.5)})
    self.boxSp1:setScale(0.7)
    self.boxSp2:setScale(0.7)

    local function refreshBoxColor(voTmp)
        acFqzzVoApi:setBoxGray(self.boxSp1,true)
        acFqzzVoApi:setBoxGray(self.boxSp2,true)
        if voTmp and voTmp.upgraded and voTmp.upgraded[acDialog.curBox] == 1 then
            acFqzzVoApi:setBoxGray(self.boxSp1)
        else
            acFqzzVoApi:setBoxGray(self.boxSp2)
        end
    end
    refreshBoxColor(vo)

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
                G_addItem(cell,self.layerNum+1,ccp(firstPosX+75*(k-1),65*0.5),65,v,{anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true,numSize=20})
                -- local icon = G_getItemIcon(v,65,not self.isMoved,self.layerNum+1,nil,nil,nil,nil,nil,true,65)
                -- icon:setPosition(ccp(firstPosX+75*(k-1),65*0.5))
                -- icon:setTouchPriority(-(self.layerNum-1)*20-3)
                -- cell:addChild(icon)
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
            local tmpSize=CCSizeMake(#reward2 * 75,65)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local firstPosX = 37.5
            for k,v in pairs(reward2) do
                G_addItem(cell,self.layerNum+1,ccp(firstPosX+75*(k-1),65*0.5),65,v,{anchorCcp=ccp(0.5,0.5),touchNum=3,isShowNum=true,numSize=20})
                -- local icon = G_getItemIcon(v,65,not self.isMoved2,self.layerNum+1,nil,nil,nil,nil,nil,true,65)
                -- icon:setPosition(ccp(firstPosX+75*(k-1),65*0.5))
                -- icon:setTouchPriority(-(self.layerNum-1)*20-3)
                -- cell:addChild(icon)
            end
            return cell
        elseif fn=="ccTouchBegan" then
            self.isMoved2=false
            return true
        elseif fn=="ccTouchMoved" then
            self.isMoved2=true
        elseif fn=="ccTouchEnded"  then
           
        end
    end
    local hd2 = LuaEventHandler:createHandler(cb2)
    self.rewardList2 = LuaCCTableView:createHorizontalWithEventHandler(hd2,CCSizeMake(240,100),nil)

    self.rewardList1:setAnchorPoint(ccp(0,0.5))
    self.rewardList1:setPosition(16,300)
    self.rewardList1:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.rewardList1,5)
    self.rewardList2:setAnchorPoint(ccp(0,0.5))
    self.rewardList2:setPosition(280,300)
    self.rewardList2:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.rewardList2,5)

    self.infoBg = G_addScale9Sp(self.bgLayer,ccp(270,220),"grayAlphaCommonBG.png",CCRect(1,1,1,1),CCSizeMake(524,150),{anchorCcp=ccp(0.5,0.5)})
    G_addSp(self.bgLayer,ccp(270,280),"newUI_bkg4.png",{anchorCcp=ccp(0.5,0.5)})
    self.infoTitle = G_addWrapLb(self.bgLayer,ccp(270,280),getlocal("ac_fqzz_bxsj_title"),G_getLS(20,16),200,{anchorCcp = ccp(0.5,0.5),lbType="center"})
    self.infoContent = G_addWrapLb(self.bgLayer,ccp(10,260),getlocal("ac_fqzz_bxsj_info").."\n"..getlocal("ac_fqzz_bxsj_info1"),G_getLS(20,16),524,{anchorCcp = ccp(0,1)})

    
    local cost = FormatItem(cfg.giftList[acDialog.curBox].Cost)
    self.needTz = cost[1].num
    self.myTz = 0
    if vo and vo.tz and vo.tz["fqzz_"..cost[1].key] then
        self.myTz = vo.tz["fqzz_"..cost[1].key]
    end
    -- self.tzPic = G_addSp(self.bgLayer,ccp(220,110),cost[1].pic,{anchorCcp=ccp(0.5,0.5)})
    self.tzPic = G_addItem(self.bgLayer,self.layerNum,ccp(230,110),60,cost[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.tzNumLb = G_addLb(self.bgLayer,ccp(270,110),self.myTz.."/"..self.needTz,18,{anchorCcp=ccp(0,0.5)})
    local buy = function()
        if self.needTz > self.myTz then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_fqzz_tzbz"),28)
        else
            local upgradeCb = function(fn,data) 
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.fqzz then
                    acFqzzVoApi:updateData(sData.data.fqzz)
                    self.tzPic:setVisible(false)
                    self.tzNumLb:setVisible(false)
                    self.btnLb:setString(getlocal("ac_fqzz_ysj"))
                    self.upgradeBtn:setEnabled(false)
                    acDialog:chooseBox(acDialog.curBox)
                    acDialog:refreshBtn()
                    self.acRewardDi1:setVisible(true)
                    self.acRewardDi1_1:setVisible(false)
                    self.acRewardDi2:setVisible(false)
                    self.acRewardDi2_1:setVisible(true)

                    refreshBoxColor(acFqzzVoApi:getAcVo())
                    
                    G_dadian2("ac_fqzz_gzbx_"..acDialog.curBox,1)
                end
            end
            socketHelper:fqzz_upgrade(upgradeCb,acDialog.curBox)
        end
    end
    self.upgradeBtn,self.menu,self.btnLb = G_addBtn(self.bgLayer,self.layerNum+1,ccp(270,50),getlocal("ac_fqzz_sjbx"),"newUI_btn1.png","newUI_btn1.png",buy,{anchorCcp=ccp(0.5,0.5)})

    if vo and vo.upgraded and vo.upgraded[acDialog.curBox] == 1 then
        self.upgradeBtn:setEnabled(false)
        self.btnLb:setString(getlocal("ac_fqzz_ysj"))
        self.tzPic:setVisible(false)
        self.tzNumLb:setVisible(false)
    end

    return self.dialogLayer
end