seaDrillWarRewardDialog = smallDialog:new()

function seaDrillWarRewardDialog:new(initTab)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.initTab = initTab
    return nc
end

function seaDrillWarRewardDialog:init(layerNum, dialogSize, acDialog)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_ryml_tab1"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    self.curTab = 1
    self.data = seaDrillWarVoApi:getCfg("pRankList")

    local btnStrTb = {
        {tabText = getlocal("alliance_war_personal")},
        {tabText = getlocal("alliance_list_scene_name")},
    }

    local tabCb = function(idx)
        self.curTab = idx
        if idx == 1 then
            self.data = seaDrillWarVoApi:getCfg("pRankList")
        else
            self.data = seaDrillWarVoApi:getCfg("aRankList")
        end
        self:changeTab()
    end
    local multiTab = G_createMultiTabbed(btnStrTb, tabCb, "newUI_tab_gold_1.png", "newUI_tab_gold_2.png", 5,22,{col1=G_ColorWhite,col2=G_ColorWhite})
    multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiTab:setTabPosition(6, self.bgSize.height - 97.5)
    multiTab:setParent(self.bgLayer, 2)

    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local lenfun = function()
        return #self.data
    end
    self.tv = G_addTv(self.bgLayer,ccp(5,10),self.layerNum,CCSizeMake(530,self.bgSize.height-110),callfun,callfun2,110,#self.data,{anchorCcp=ccp(0,0),getLenFun=lenfun})

    multiTab:tabClick(self.initTab)
    return self.dialogLayer
end

function seaDrillWarRewardDialog:tvHandler(cell,idx,cellH)
    local data = self.data[idx+1]
    G_addScale9Sp(cell,ccp(265,55),"ac_bbw_rank_bkg4.png",CCRect(0,0,0,0),CCSizeMake(630,107),{anchorCcp=ccp(0.5,0.5)})
    
    if idx < 3 then
        G_addSp(cell,ccp(0,55),"seaDrillWar_rank"..(idx+1)..".png",{anchorCcp=ccp(0,0.5)})
    else
        G_addLb(cell,ccp(50,55),data.rank[1].."-"..data.rank[2],20,{anchorCcp=ccp(0.5,0.5)})
    end

    local reward = FormatItem(data.r,nil,true)
    for k,v in pairs(reward) do
        G_addItem(cell,self.layerNum,ccp(40+100*k,55),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,showFdj=true})
    end
end

function seaDrillWarRewardDialog:changeTab()
    self.tv:reloadData()
end