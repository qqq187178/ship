acXrdzRankDialog = smallDialog:new()

function acXrdzRankDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self
    return nc
end

function acXrdzRankDialog:init(layerNum,dialogSize,acDialog,data1,data2,mydata)
    base:addNeedRefresh(self)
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

    local titleLb = GetTTFLabelWrap(getlocal("mainRank"),24,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    self.yestNode = CCNode:create()
    self.yestNode:setPosition(0,0)
    self.bgLayer:addChild(self.yestNode)
    self.todayNode = CCNode:create()
    self.todayNode:setPosition(0,0)
    self.bgLayer:addChild(self.todayNode)

    local tab1Cb = function()
        self.yestNode:setPosition(0,0)
        self.todayNode:setPosition(9999,0)
    end

    local tab2Cb = function()
        self.yestNode:setPosition(9999,0)
        self.todayNode:setPosition(0,0)
    end

    local btnStrTb = {
        {tabText = getlocal("ac_xrdz_yestRank")},
        {tabText = getlocal("ac_xrdz_todayRank")},
    }

    local tabCb = function(idx)
        if idx == 1 then
            tab1Cb()
        elseif idx == 2 then
            tab2Cb()
        end
    end
    local multiTab = G_createMultiTabbed(btnStrTb, tabCb, "newUI_tab_gold_1.png", "newUI_tab_gold_2.png", 4,20,{col1=ccc3(255,255,255),col2=ccc3(112,148,163)})
    multiTab:setTabTouchPriority(-(self.layerNum - 1) * 20 - 4)
    multiTab:setTabPosition(6, self.bgSize.height-105)
    multiTab:setParent(self.bgLayer, 2)
    multiTab:tabClick(1)

    self.rankData = data1
    self.rankData2 = data2

    if #self.rankData == 0 then
        G_addWrapLb(self.yestNode,ccp(270,400),getlocal("serverWarLocal_noData"),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    end
    if #self.rankData2 == 0 then
        G_addWrapLb(self.todayNode,ccp(270,400),getlocal("serverWarLocal_noData"),G_getLS(20,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    end


    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end

    self.tv = G_addTv(self.yestNode,ccp(10,100),self.layerNum,CCSizeMake(520,590),callfun,callfun2,100,#self.rankData,{anchorCcp=ccp(0,0)})

    G_addScale9Sp(self.yestNode,ccp(270,80),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,100),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.yestNode,ccp(30,110),getlocal("ac_yjxd_rank_myrank",{mydata[1][2]~= -1 and mydata[1][2] or getlocal("ac_zlcb_wsb")}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.yestNode,ccp(30,80),getlocal("ac_yjxd_rank_myscore",{mydata[1][1] or 0}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.yestNode,ccp(30,50),getlocal("ac_xrdz_rank_bdygd"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local callfun3 = function(cell,idx,cellH)
        self:tvHandler2(cell,idx,cellH)
    end
    local callfun4 = function(isMoved)
        self.isMoved = isMoved
    end

    self.tv2 = G_addTv(self.todayNode,ccp(10,100),self.layerNum,CCSizeMake(520,590),callfun3,callfun4,100,#self.rankData2,{anchorCcp=ccp(0,0)})

    local jlyl = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzRankRewardDialog"
        local openDialog=acXrdzRankRewardDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 720))
        sceneGame:addChild(sd,self.layerNum+1)  
    end

    G_addBtn(self.yestNode,self.layerNum,ccp(500,80),"","ac_xrdz_reward.png","ac_xrdz_reward.png",jlyl,{anchorCcp=ccp(0.5,0.5)})
    
    G_addScale9Sp(self.todayNode,ccp(270,80),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(520,100),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.todayNode,ccp(30,110),getlocal("ac_yjxd_rank_myrank",{mydata[2][2] ~= -1 and mydata[2][2] or getlocal("ac_zlcb_wsb")}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(self.todayNode,ccp(30,80),getlocal("ac_yjxd_rank_myscore",{mydata[2][1] or 0}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    self.timeLb = G_addLb(self.todayNode,ccp(30,50),getlocal("ac_xrdz_bddjs",{self:timeStr()}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    -- G_addLb(self.todayNode,ccp(30,40),getlocal("ac_yjxd_rank_bdygd"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local jlyl = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acXrdzRankRewardDialog"
        local openDialog=acXrdzRankRewardDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 720))
        sceneGame:addChild(sd,self.layerNum+1)  
    end

    G_addBtn(self.todayNode,self.layerNum,ccp(500,80),"","ac_xrdz_reward.png","ac_xrdz_reward.png",jlyl,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end

function acXrdzRankDialog:timeStr()
    local time = G_getWeeTs(base.serverTime) + 86400 - base.serverTime
    local hour = math.floor(time/3600)
    if hour < 10 then
        hour = "0"..hour
    end
    local min = math.floor((time%3600)/60)
    if min < 10 then
        min = "0"..min
    end
    local sec = time % 60
    if sec < 10 then
        sec = "0"..sec
    end
    return hour..":"..min..":"..sec
end

function acXrdzRankDialog:tvHandler(cell,idx,cellH)
    local data = self.rankData[idx+1]
    local bgStr = "ac_xrdz_rankBg.png"
    if idx == 0 then
        bgStr = "ac_xrdz_rankBg1.png"
    elseif idx == 1 then
        bgStr = "ac_xrdz_rankBg2.png"
    elseif idx == 2 then
        bgStr = "ac_xrdz_rankBg3.png"
    end
    G_addSp(cell,ccp(0,cellH/2),bgStr,{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(40,cellH/2),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5)})
    if idx == 0 then
        G_addSp(cell,ccp(40,cellH/2),"ac_xrdz_t1.png",{anchorCcp=ccp(0.5,0.5)})
    elseif idx == 1 then
        G_addSp(cell,ccp(40,cellH/2),"ac_xrdz_t2.png",{anchorCcp=ccp(0.5,0.5)})
    elseif idx == 2 then
        G_addSp(cell,ccp(40,cellH/2),"ac_xrdz_t3.png",{anchorCcp=ccp(0.5,0.5)})
    end
    local stage,score = acXrdzVoApi:getStageByScore(data[7])
    G_addLb(cell,ccp(200,cellH/2),data[3],G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addSp(cell,ccp(400,cellH/2),"ac_xrdz_dw"..stage..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
    -- G_addLb(cell,ccp(480,cellH/2),getlocal("ac_xrdz_duanwei"..data.stage),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(460,cellH/2),score,G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local head = playerVoApi:getPlayerPhotoSpGroup(data[4],{data[5],data[6]},"Icon_BG.png",nil)
    head:setPosition(ccp(140,cellH/2))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    cell:addChild(head,2)
end

function acXrdzRankDialog:tvHandler2(cell,idx,cellH)
    local data = self.rankData2[idx+1]
    local bgStr = "ac_xrdz_rankBg.png"
    if idx == 0 then
        bgStr = "ac_xrdz_rankBg1.png"
    elseif idx == 1 then
        bgStr = "ac_xrdz_rankBg2.png"
    elseif idx == 2 then
        bgStr = "ac_xrdz_rankBg3.png"
    end
    G_addSp(cell,ccp(0,cellH/2),bgStr,{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(40,cellH/2),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5)})
    if idx == 0 then
        G_addSp(cell,ccp(40,cellH/2),"ac_xrdz_t1.png",{anchorCcp=ccp(0.5,0.5)})
    elseif idx == 1 then
        G_addSp(cell,ccp(40,cellH/2),"ac_xrdz_t2.png",{anchorCcp=ccp(0.5,0.5)})
    elseif idx == 2 then
        G_addSp(cell,ccp(40,cellH/2),"ac_xrdz_t3.png",{anchorCcp=ccp(0.5,0.5)})
    end
    local stage,score = acXrdzVoApi:getStageByScore(data[7])
    G_addLb(cell,ccp(200,cellH/2),data[3],G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addSp(cell,ccp(400,cellH/2),"ac_xrdz_dw"..stage..".png",{anchorCcp=ccp(0.5,0.5),scale=0.4})
    -- G_addLb(cell,ccp(480,cellH/2),getlocal("ac_xrdz_duanwei"..data.stage),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    G_addLb(cell,ccp(460,cellH/2),score,G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    local head = playerVoApi:getPlayerPhotoSpGroup(data[4],{data[5],data[6]},"Icon_BG.png",nil)
    head:setPosition(ccp(140,cellH/2))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    cell:addChild(head,2)
end

function acXrdzRankDialog:tick()
    if self.timeLb then
        self.timeLb:setString(getlocal("ac_xrdz_bddjs",{self:timeStr()}))
    end
end

function acXrdzRankDialog:dispose()
    base:removeFromNeedRefresh(self)
end