acXrdzEndDialog = smallDialog:new()

function acXrdzEndDialog:new(data,num,score)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil
    self.data = data
    self.num = num
    self.score = score
    return nc
end

function acXrdzEndDialog:init(layerNum, dialogSize, acDialog,quit)
    self.layerNum = layerNum
    self.dialogSize = dialogSize
    self.acDialog = acDialog

    local vo = acXrdzVoApi:getAcVo()
    local cfg = acXrdzVoApi:getCfg()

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
    G_addLb(self.bgLayer,ccp(self.bgSize.width/2,self.bgSize.height-22),getlocal("ac_xrdz_jiesuan"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local function nilFunc()
    	self:close()
	end

    local closeBtnItem = GetButtonItem("newUI_closeBtn.png","newUI_closeBtn.png","newUI_closeBtn.png",nilFunc,nil,nil,nil)
    closeBtnItem:setAnchorPoint(CCPointMake(0,1))    
    local closeBtn = CCMenu:createWithItem(closeBtnItem)
    closeBtn:setTouchPriority(-(layerNum-1)*20-9)
    closeBtn:setPosition(ccp(self.bgSize.width-closeBtnItem:getContentSize().width-8,self.bgSize.height-8))
    dialogBg:addChild(closeBtn)

    local comp = function(a,b)
        if a[5] == 0 and b[5] ~= 0 then
            return false
        else
            return a[5] < b[5]
        end
    end
    table.sort(self.data,comp)

    -- self.data = {
    --     {
    --         server="202-15004",
    --         0,
    --         "玩家名字七个字",
    --         0,
    --         0
    --     },
    --     {
    --         server="202-15004",
    --         0,
    --         "玩家名字七个字",
    --         0,
    --         0
    --     },
    --     {
    --         server="202-15004",
    --         0,
    --         "玩家名字七个字",
    --         0,
    --         0
    --     },
    --     {
    --         server="202-15004",
    --         0,
    --         "玩家名字七个字",
    --         0,
    --         0
    --     },
    -- }

    G_addScale9Sp(self.bgLayer,ccp(270,self.bgSize.height-60),"grayAlphaCommonBG.png",CCRect(0,0,0,0),CCSizeMake(524,230),{anchorCcp=ccp(0.5,1)})

    G_addSp(self.bgLayer,ccp(270,self.bgSize.height-300),"ac_xrdz_stageBg.png",{anchorCcp=ccp(0.5,1)})

    local selfRank = 1
    for i=1,4,1 do
        local data = self.data[i]
        local posX = 135*i-67.5

        local rankStr = getlocal("ac_qcbs_phjl1",{data[5]})
        if data[5] == 0 then
            rankStr = getlocal("local_war_incomplete")
        end
        local name = data[3]
        if data[6] and data[6] ~= 0 and data[7] and data[7] ~= 0 and data[8] and data[8] ~= 0 then
            name = acXrdzVoApi:getRobotName(data[6],data[7],data[8])
        end

        local rankLb = G_addLb(self.bgLayer,ccp(posX,600),rankStr,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(249,78,65)})
        if data[5] ~= 0 then
            rankLb:setColor(G_ColorGreenNew)
        end
        G_addLb(self.bgLayer,ccp(posX,580),name,G_getLS(18,16),{anchorCcp=ccp(0.5,0.5)})
        G_addSp(self.bgLayer,ccp(posX,500),"ac_xrdz_xr"..i..".png",{anchorCcp=ccp(0.5,0.5),scale=0.64})
        if data[4] >= 50 then
            G_addOneEff(self.bgLayer,ccp(posX,500),8,"ac_xrdz_doneEff",{anchorCcp=ccp(0.5,0.5),scale=0.64,blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        end
        if data[3] == playerVoApi:getPlayerName() then
            -- rankLb:setFontSize(G_getLS(22,18))
            -- rankLb:setPositionY(750)
            G_addSp(self.bgLayer,ccp(posX,630),"ac_xrdz_jt.png",{anchorCcp=ccp(0.5,0.5)})
            selfRank = i
        end
    end

    local addScore = cfg.rankPoint[self.data[selfRank][5]]
    if addScore == nil or quit == true then
        addScore = 0
    end
    -- local myscore = vo.myTodayScore
    local myscore1 = self.score - addScore
    local myscore = self.score
    local mydw1 = 1
    local mydw = 1
    for k,v in pairs(cfg.levelList) do
        if v.upNeed and myscore >= v.upNeed then
            myscore = myscore - v.upNeed
            mydw = mydw + 1
        else
            break
        end
    end
    for k,v in pairs(cfg.levelList) do
        if v.upNeed and myscore1 >= v.upNeed then
            myscore1 = myscore1 - v.upNeed
            mydw1 = mydw1 + 1
        else
            break
        end
    end
    local sp1 = G_addSp(self.bgLayer,ccp(270,300),"ac_xrdz_dw"..mydw1..".png",{anchorCcp=ccp(0.5,0.5)})
    local sp2 = G_addSp(self.bgLayer,ccp(270,300),"ac_xrdz_dw"..mydw..".png",{anchorCcp=ccp(0.5,0.5)})
    sp2:setScale(0)
    if mydw ~= mydw1 then
        -- local fade1 = CCFadeTo:create(1,0)
        -- local fade2 = CCFadeTo:create(1,255)
        -- sp1:runAction(fade1)
        -- sp2:runAction(fade2)
        local delay = CCDelayTime:create(0.25)
        local arr = CCArray:create()
        local sc1 = CCScaleTo:create(0.16,1.1,1.1)
        local sc2 = CCScaleTo:create(0.16,1.15,1.15)
        local sc3 = CCScaleTo:create(0.18,0.98,0.98)
        local sc4 = CCScaleTo:create(0.5,1,1)
        arr:addObject(delay)
        local eff = function()
            G_addOneEff(self.bgLayer,ccp(270,350),10,"ac_xrdz_dwUpEff",{anchorCcp=ccp(0.5,0.5),blendInfo={GL_SRC_ALPHA,GL_ONE},isOne=true})
        end
        arr:addObject(CCCallFunc:create(eff))
        arr:addObject(sc1)
        arr:addObject(sc2)
        arr:addObject(sc3)
        arr:addObject(sc4)
        local seq = CCSequence:create(arr)
        
        sp2:runAction(seq)
    end
    G_addLb(self.bgLayer,ccp(230,190),self.score - addScore,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(270,190),"->",G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    G_addLb(self.bgLayer,ccp(310,190),self.score,G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})

    local itemNum = 1

    G_addLb(self.bgLayer,ccp(300,130),getlocal("ac_xrdz_bchddj"),G_getLS(20,16),{anchorCcp=ccp(1,0.5)})
    G_addItem(self.bgLayer,self.layerNum,ccp(350,130),60,FormatItem({xrdz={{p2=1,index=itemNum}}})[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    G_addLb(self.bgLayer,ccp(390,130),"x"..self.num,20,{anchorCcp=ccp(0,0.5)})

    local nilFunc = function()
        self:close()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(270,70),getlocal("coverFleetBack"),"newUI_btn4.png","newUI_btn4.png",nilFunc,{anchorCcp=ccp(0.5,0.5)})

    return self.dialogLayer
end