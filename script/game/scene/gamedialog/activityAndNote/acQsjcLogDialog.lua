acQsjcLogDialog = smallDialog:new()

function acQsjcLogDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    return nc
end

function acQsjcLogDialog:init(layerNum, dialogSize, callFun)
    self.layerNum = layerNum
    self.callFun = callFun
    local vo = acQsjcVoApi:getAcVo()
    local cfg = acQsjcVoApi:getCfg()

    local dialogBg = LuaCCScale9Sprite:createWithSpriteFrameName("ac_qsjc_window.png", CCRect(268, 50, 1, 1),function()end)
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
    local touchDialogBg1 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg1:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,(G_SH-660)/2)
    touchDialogBg1:setContentSize(rect)
    touchDialogBg1:setOpacity(1)
    touchDialogBg1:setPosition(ccp(0,-G_SH/2))
    touchDialogBg1:setAnchorPoint(ccp(0.5,0))
    self.dialogLayer:addChild(touchDialogBg1,1);
    local touchDialogBg2 = LuaCCScale9Sprite:createWithSpriteFrameName("BlackAlphaBg.png",CCRect(10, 10, 1, 1),touchDialog);
    touchDialogBg2:setTouchPriority(-(self.layerNum-1)*20-6)
    local rect=CCSizeMake(640,(G_SH-660)/2)
    touchDialogBg2:setContentSize(rect)
    touchDialogBg2:setOpacity(1)
    touchDialogBg2:setPosition(ccp(0,G_SH/2))
    touchDialogBg2:setAnchorPoint(ccp(0.5,1))
    self.dialogLayer:addChild(touchDialogBg2,1);
	
	self.dialogLayer:addChild(self.bgLayer,1)
	self.dialogLayer:setTouchPriority(-(self.layerNum-1)*20-1)
	self.dialogLayer:setBSwallowsTouches(true)
    self.dialogLayer:setPosition(ccp(G_SW/2,G_SH/2))
    self.dialogLayer:setAnchorPoint(ccp(0.5,0.5))

    local titleLb = GetTTFLabelWrap(getlocal("ac_qsjc_logTitle"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
    titleLb:setAnchorPoint(ccp(0.5,0.5))
	titleLb:setPosition(self.bgSize.width*0.5, self.bgSize.height-25)
	dialogBg:addChild(titleLb,2)

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("ac_qsjc_close.png","ac_qsjc_close.png","ac_qsjc_close.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-10,self.bgSize.height-10))
    dialogBg:addChild(closeBtn)

    -- G_addLb(self.bgLayer,ccp(280,650),getlocal("ac_qsjc_xzjlzdbc",{cfg.recordNums}),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})

    local addLog = function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.qsjc then
            acQsjcVoApi:updateData(sData.data.qsjc)
            if self.bgLayer and tolua.cast(self.bgLayer, "LuaCCScale9Sprite") then
                self:self_refreshData()
                local callfun = function(cell,idx,cellH)
                    self:tvHandler(cell,idx,cellH)
                end
                local callfun2 = function(isMoved)
                    self.isMoved = isMoved
                end
                local lenFunc = function()
                    return #self.logData
                end
                self.tv = G_addTv(self.bgLayer,ccp(8,80),self.layerNum,CCSizeMake(524,550),callfun,callfun2,165,1,{anchorCcp=ccp(0,0),getLenFun=lenFunc})
            end
        end
    end

    socketHelper:qsjc_refresh(addLog)


    local function drawFun()
        local drawFuns = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.qsjc then
                acQsjcVoApi:updateData(sData.data.qsjc)
                FormatItem2(sData.data.reward, true, true)
                self:self_refreshTv()
            end
        end
        socketHelper:acQsjc_receive(drawFuns, true)
    end
    local drawBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(270,40),getlocal("play_oneKey1"),"newUI_btn5.png","newUI_btn5.png",drawFun,{anchorCcp=ccp(0.5,0.5)})
    drawBtn:setVisible(acQsjcVoApi:canQuickDrawFun())
    self.drawBtn = drawBtn

    return self.dialogLayer
end

function acQsjcLogDialog:tvHandler(cell,idx,cellH)
    G_addScale9Sp(cell,ccp(262,75),"ac_qsjc_logBg.png",CCRect(0,0,0,0),CCSizeMake(524,140),{anchorCcp=ccp(0.5,0.5)})
    G_addScale9Sp(cell,ccp(262,125),"ac_qsjc_title1.png",CCRect(0,0,0,0),CCSizeMake(524,34),{anchorCcp=ccp(0.5,0.5)})

    local log = G_clone(self.logData[idx+1])
    local cfg = acQsjcVoApi:getCfg()

    local dateLb = G_addLb(cell,ccp(5,125),getlocal("ac_qsjc_day2",{cfg.acYear,log.date[1],log.date[2]}),G_getLS(20,15),{anchorCcp=ccp(0,0.5)})
    G_addItem(cell,self.layerNum,ccp(180,125),30,FormatItem(cfg.acProp1)[1],{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(240,125),"+"..log.db[1] or 0,18,{anchorCcp=ccp(0.5,0.5)})
    -- G_addItem(cell,self.layerNum,ccp(350,125),30,FormatItem(cfg.acProp2)[1],{anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(cell,ccp(410,125),"+"..log.db[2] or 0,18,{anchorCcp=ccp(0.5,0.5)})
    -- local getLb = G_addLb(cell,ccp(dateLb:getContentSize().width+20,125),getlocal("ac_qsjc_getDaibi",log.db),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    G_addLb(cell,ccp(262,100),getlocal("ac_qsjc_stage"..log.stage),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})
    G_addLb(cell,ccp(262,70),"VS",32,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(188,0,48)})

    G_addSp(cell,ccp(164,70),"ac_qsjc_flag"..log.t1..".png",{anchorCcp=ccp(0.5,0.5),scale=0.7})
    G_addSp(cell,ccp(360,70),"ac_qsjc_flag"..log.t2..".png",{anchorCcp=ccp(0.5,0.5),scale=0.7})
    G_addLb(cell,ccp(54,70),getlocal("ac_qsjc_country"..log.t1),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(65,150,87)})
    G_addLb(cell,ccp(470,70),getlocal("ac_qsjc_country"..log.t2),18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(65,150,87)})
    -- G_addLb(cell,ccp(30,80),log.score1,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    -- G_addLb(cell,ccp(470,80),log.score2,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(cell,ccp(262,30),log.score1.."  :  "..log.score2,18,{anchorCcp=ccp(0.5,0.5),fColor=ccc3(58,96,83)})

    if log.xiazhu == 1 or log.xiazhu == 3 then
        G_addSp(cell,ccp(204,60),"ac_qsjc_choose.png",{anchorCcp=ccp(0.5,0.5)})
    end
    if log.xiazhu == 2 or log.xiazhu == 3 then
        G_addSp(cell,ccp(400,60),"ac_qsjc_choose.png",{anchorCcp=ccp(0.5,0.5)})
    end

    if log.drawState==2 then
        -- G_addSp(cell,ccp(500,125),"ac_qsjc_success.png",{anchorCcp=ccp(0.5,0.5)})
        local function drawFun()
            local drawFuns = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.qsjc then
                    acQsjcVoApi:updateData(sData.data.qsjc)
                    FormatItem2(sData.data.reward, true, true)
                    self:self_refreshTv()
                end
            end
            socketHelper:acQsjc_receive(drawFuns, nil, log.day, log.day2)
        end
        G_addBtn(cell,self.layerNum,ccp(500,125),"","ac_qsjc_success.png","newUI_btn5.png",drawFun,{anchorCcp=ccp(0.5,0.5)})
    elseif log.drawState==1 then
        G_addSp(cell,ccp(500,125),"ac_qsjc_fail.png",{anchorCcp=ccp(0.5,0.5)})
    end
end

function acQsjcLogDialog:self_refreshData()
    local data=acQsjcVoApi:getGuess()
    acQsjcVoApi:checkCanQuickDraw(data)
    self.logData = {}
    for k,v in pairs(data) do
        for k2,v2 in pairs(v) do
            local logTb = v2[5]
            if logTb then
                local log = {}
                local race = G_clone(acQsjcVoApi:getCfg().guessList[logTb[2]][logTb[3]])
                log.date = acQsjcVoApi:getGameDate(race)
                log.stage = race.group
                log.db = logTb[7]
                log.t1 = logTb[5][1]
                log.t2 = logTb[5][2]
                log.score1 = logTb[6][1]
                log.score2 = logTb[6][2]
                log.xiazhu = logTb[4]
                log.drawState = 0 -- 0没押注 1已经领取 2可领取 3押注失败
                log.time = logTb[1]
                log.day = k
                log.day2 = k2

                if v2[1]==-1 then
                    log.drawState=0
                elseif v2[3]==1 then
                    log.drawState = 1
                else
                    log.drawState = 2
                end

                table.insert(self.logData,log)
            end
        end
    end

    local function sortFun(a, b)
        if a and b and a.day2 and b.day2 then
            local day1 = tonumber(a.day2) or tonumber(RemoveFirstChar(a.day2))
            local day2 = tonumber(b.day2) or tonumber(RemoveFirstChar(b.day2))
            return day1>day2
        end
    end
    table.sort( self.logData, sortFun )
end


function acQsjcLogDialog:self_refreshTv()
    if self.drawBtn then
        self.drawBtn:setVisible(acQsjcVoApi:canQuickDrawFun())
    end
    if self.tv then
        self:self_refreshData()
        local recordPoint=self.tv:getRecordPoint()
        self.tv:reloadData()
        self.tv:recoverToRecordPoint(recordPoint)
    end
    if self.callFun then
        self.callFun()
    end
end