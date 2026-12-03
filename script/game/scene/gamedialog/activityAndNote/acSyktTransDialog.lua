acSyktTransDialog = smallDialog:new()

function acSyktTransDialog:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acSyktTransDialog:init(layerNum,dialogSize,acDialog,index)
    self.layerNum = layerNum
    self.acDialog = acDialog
    self.index=index
    local vo = acSyktVoApi:getAcVo()
    local cfg = acSyktVoApi:getCfg()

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

    local titleLb = GetTTFLabelWrap(getlocal("ac_sykt_ys"..vo.queue[index][2]-1),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-45),"newUI_bkg10.png",{anchorCcp=ccp(0.5,1)})
    G_addSp(dialogBg,ccp(270,self.bgSize.height-150),"ac_sykt_bw"..(vo.queue[index][2]-1)..".png",{anchorCcp=ccp(0.5,0.5)})

    G_addScale9Sp(dialogBg,ccp(270,self.bgSize.height-360),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(540,200),{anchorCcp=ccp(0.5,0.5)})

    G_addItem(dialogBg,self.layerNum,ccp(270,self.bgSize.height-330),80,FormatItem(vo.queue[index][5])[1],{anchorCcp=ccp(0.5,0.5),isShowNum=true})

    local descStr = getlocal("ac_sykt_transDesc1")
    for k,v in pairs(vo.queue) do
        if v[1] == 2 then
            descStr = getlocal("ac_sykt_transDesc")
        elseif v[1] == 3 then
            descStr = getlocal("ac_sykt_transDesc2")
        end
    end

    self.descLb = G_addWrapLb(dialogBg,ccp(270,220),descStr,G_getLS(18,16),500,{anchorCcp=ccp(0.5,0.5),lbType="center"})
    
    self.time = vo.queue[index][3]
    self.timeLb = G_addLb(dialogBg,ccp(390,100),acDialog:formatTime(self.time),20,{anchorCcp=ccp(0.5,0.5)})
    local price = math.ceil(self.time / 60 * cfg.rewardList[vo.queue[index][2]].timeCost)
    local jscb = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local acVo = acSyktVoApi:getAcVo()
                acVo:updateSpecialData(sData.data.sykt)
                self.acDialog.queue:reloadData()
                self:turnToGet()
                base:removeFromNeedRefresh(self)
                playerVoApi:setGems(playerVoApi:getGems()-sData.data.sykt.gems)
            end
        end
        local sendReq = function()
            socketHelper:sykt_accelerate(index,cb)
        end
        local cancel = function()
            
        end
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sendReq,getlocal("ac_sykt_qrjs_title"),getlocal("ac_sykt_qrjs_content",{price}),nil,self.layerNum+1,nil,nil,cancel,getlocal("ac_sykt_qrjs_btn"),"")
    end

    self.zsPic = G_addSp(dialogBg,ccp(120,100),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.zsLb = G_addLb(dialogBg,ccp(150,100),""..price,18,{anchorCcp=ccp(0,0.5)})
    self.jsBtn = G_addBtn(dialogBg,self.layerNum,ccp(150,50),getlocal("ac_sykt_ljhd"),"newUI_btn1.png","newUI_btn1.png",jscb,{anchorCcp=ccp(0.5,0.5)})

    local startcb = function()
        for k,v in pairs(vo.queue) do
            if v[1] == 2 then
                smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_sykt_qtdlzzkc"),28)
                do return end
            end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local acVo = acSyktVoApi:getAcVo()
                acVo:updateSpecialData(sData.data.sykt)
                self.acDialog.queue:reloadData()
                base:addNeedRefresh(self)
                self.startBtn:setEnabled(false)
                self.descLb:setString(getlocal("ac_sykt_transDesc"))
            end
        end
        socketHelper:sykt_exploit(index,cb)
    end

    self.startBtn = G_addBtn(dialogBg,self.layerNum,ccp(390,50),getlocal("ac_sykt_ksys"),"newUI_btn1.png","newUI_btn1.png",startcb,{anchorCcp=ccp(0.5,0.5)})
    
    if vo.queue[index][1] == 2 then
        self.startBtn:setEnabled(false)
        base:addNeedRefresh(self)
        self.timeSp = G_addSp(dialogBg,ccp(330,100),"ac_sykt_time2.png",{anchorCcp=ccp(0.5,0.5)})
        self.timeLb:setColor(G_ColorGreen)
    elseif vo.queue[index][1] == 3 then
        self:turnToGet()
    elseif vo.queue[index][1] == 1 then
        self.timeSp = G_addSp(dialogBg,ccp(330,100),"ac_sykt_time1.png",{anchorCcp=ccp(0.5,0.5)})
        -- self.timeLb:setColor(G_ColorRed)
    end

    return self.dialogLayer
end

function acSyktTransDialog:turnToGet()
    self.jsBtn:setVisible(false)
    self.startBtn:setVisible(false)
    self.timeLb:setVisible(false)
    self.descLb:setString(getlocal("ac_sykt_transDesc2"))
    self.zsLb:setVisible(false)
    self.zsPic:setVisible(false)
    if self.timeSp then
        self.timeSp:setVisible(false)
    end
    local getReward = function()
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true then
                local acVo = acSyktVoApi:getAcVo()
                acVo:updateSpecialData(sData.data.sykt)
                self.acDialog.queue:reloadData()
                FormatItem2(sData.data.sykt.reward,true,true)
                G_dadian("ac_sykt_lj"..self.index,1)
                self:close()
            end
        end
        socketHelper:sykt_reward(self.index,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,50),getlocal("daily_scene_get"),"newUI_btn1.png","newUI_btn1.png",getReward,{anchorCcp=ccp(0.5,0.5)})
end

function acSyktTransDialog:tick()
    if self.time>0 then
        self.time = self.time-1
        self.timeLb:setString(self.acDialog:formatTime(self.time))
        if self.time == 0 then
            self:turnToGet()
            base:removeFromNeedRefresh(self)
        end
    end
end