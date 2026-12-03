acCszxRewardDialog = smallDialog:new()

function acCszxRewardDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acCszxRewardDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.acDialog = acDialog
    local vo = acCszxVoApi:getAcVo()
    local cfg = acCszxVoApi:getCfg()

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

    -- G_addSp(self.bgLayer,ccp(270,self.bgSize.height-45),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1)})
    G_addScale9Sp(self.bgLayer,ccp(270,self.bgSize.height-45),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(self.bgSize.width,self.bgSize.height-165),{anchorCcp=ccp(0.5,1)})
    

    local titleLb = GetTTFLabelWrap(getlocal("ac_cszx_bdyl"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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
    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-70),"ac_cszx_rewardDi.png",{anchorCcp=ccp(0.5,0.5)})
    G_addWrapLb(self.bgLayer,ccp(270,self.bgSize.height-70),getlocal("ac_cszx_sjhdyxjl"),G_getLS(20,16),400,{anchorCcp=ccp(0.5,0.5),lbType="center"})

    local reward1 = FormatItem(cfg.p2,nil,true)
    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(#reward1 * 100,90)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local firstPosX = 45
            for k,v in pairs(reward1) do
                local icon = G_getItemIcon(v,80,true,self.layerNum+1,nil,nil,nil,nil,nil,true,80)
                icon:setPosition(ccp(firstPosX+90*(k-1),90*0.5))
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
    self.rewardList1 = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(450,100),nil)
    -- G_addRewardListTableView(self.bgLayer,CCSizeMake(450,150),ccp(270,self.bgSize.height-250),self.layerNum,FormatItem(cfg.p2))

    self.rewardList1:setAnchorPoint(ccp(0.5,0.5))
    self.rewardList1:setPosition(90,140)
    self.rewardList1:setTableViewTouchPriority(-(self.layerNum-1)*20-5)
    self.bgLayer:addChild(self.rewardList1,5)

    local getBoxFunc = function()
        if vo and vo.unlockBaodi == true then
            if vo.boxNum == 0 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cszx_nobaodi"),28)
            else
                local getBoxFunc = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.cszx then
                        acCszxVoApi:updateData(sData.data.cszx)
                        G_dadian("ac_cszx_baodi",1)
                        self.acDialog:refreshBaodi()
                        -- eventDispatcher:dispatchEvent("cszx.useBaodi")
                    end
                    G_dayin(sData.data.cszx.reward)
                    if ret == true and sData.data.cszx.reward then
                        FormatItem2(sData.data.cszx.reward[1],false,true)
                    end
                end
                socketHelper:cszx_boxReward(getBoxFunc)
            end
        else
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_cszx_bdwkq"),28)
        end
    end

    self.lqBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(270,60),getlocal("daily_scene_get"),"newUI_btn1.png","newUI_btn1.png",getBoxFunc,{anchorCcp=ccp(0.5,0.5)})
    return self.dialogLayer
end