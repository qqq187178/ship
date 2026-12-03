acSzrhTab1 = commonDialog:new()

function acSzrhTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acSzrhTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acSzrhTab1:initTableView()
    local vo = acSzrhVoApi:getAcVo()
    local cfg = acSzrhVoApi:getCfg()
    
    local bkgStr = "public/acSzrh/acSzrh_bkg.jpg"
    if G_isIPad(1,2) == 1 then
        bkgStr = "public/acSzrh/acSzrh_bkg_ipad.jpg"
    end
    G_addSp_noPlist(self.bgLayer,bkgStr,ccp(0,G_SH-80),{anchorCcp=ccp(0,1),childNum=-1})

    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et-86400)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1)})

    local infoStr = "ac_szrh_info"
    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-180), 8, infoStr,{anchorCcp=ccp(0.5,0.5),paramTb={{},{},{},{},{},{cfg.timeNeed},{cfg.pointNeed},{cfg.maxNum}}})

    self.item1 = 5
    self.item2 = 0
    if vo then
        self.item1 = vo.p1
        self.item2 = vo.p2
    end
    G_addSp(self.bgLayer,ccp(G_SW-100,450),"newUI_numBkg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    G_addItem(self.bgLayer,self.layerNum,ccp(G_SW-140,450),50,FormatItem(cfg.drawProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.item1Lb = G_addLb(self.bgLayer,ccp(G_SW-90,450),""..self.item1,20,{anchorCcp=ccp(0.5,0.5)})
    local getway1 = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSzrhBuyDialog"
        local sd = acSzrhBuyDialog:new()
        local dialog = sd:init(self.layerNum+1,CCSizeMake(540,500),self)
        sceneGame:addChild(dialog,self.layerNum+1)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-40,450),"","newUI_plusBtn.png","newUI_plusBtn.png",getway1,{anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer,ccp(G_SW-100,390),"newUI_numBkg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    G_addItem(self.bgLayer,self.layerNum,ccp(G_SW-140,390),50,FormatItem(cfg.drawProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true})
    self.item2Lb = G_addLb(self.bgLayer,ccp(G_SW-90,390),""..self.item2,20,{anchorCcp=ccp(0.5,0.5)})
    local getway2 = function()
        G_closeAllCommonDialog()
        mainUiQuickBtn:showDailyHappy("tjlb")
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-40,390),"","newUI_plusBtn.png","newUI_plusBtn.png",getway2,{anchorCcp=ccp(0.5,0.5)})

    self.curNum = 50
    self.maxNum = 100
    if vo then
        self.curNum = vo.jd or 0
        for i=1,vo.gotjd,1 do
            local curNeed
            if i > #cfg.rewardkList then
                curNeed = cfg.needNum2
            elseif i == 1 then
                curNeed = cfg.rewardkList[1].needNum
            else
                curNeed = cfg.rewardkList[i].needNum - cfg.rewardkList[i-1].needNum 
            end
            if self.curNum < curNeed then
                break
            end
            self.curNum = self.curNum - curNeed
        end
        
        local stage = vo.gotjd+1
        if stage > #cfg.rewardkList then
            self.maxNum = cfg.needNum2
        else
            if stage == 1 then
                self.maxNum = cfg.rewardkList[stage].needNum
            else
                self.maxNum = cfg.rewardkList[stage].needNum - cfg.rewardkList[stage-1].needNum
            end
        end
    end
    self.bkgSp,self.proSp,self.proLb=G_addPro(self.bgLayer, ccp(G_SW/2,G_isIPad(G_SH-240,G_SH-250)), "ac_szrh_pro.png", "ac_szrh_probkg.png", self.curNum, self.maxNum, {anchorX=0.5, childNum=2, proStr=self.curNum.."/"..self.maxNum,scaleX=0.9})

    local boxCb = function()
        if self.curNum < self.maxNum then
            local stage = vo.gotjd+1
            if stage > #cfg.rewardkList then
                stage = #cfg.rewardkList
            end
            G_showReward_new(self.layerNum+1,CCSizeMake(600,650),nil,nil,{},{cfg.rewardkList[stage].r},getlocal("ac_jjhd_award"))
        else
            local cb = function(fn,data)
                local ret, sData = base:checkServerData(data)
                if ret == true and sData.data.szrh then
                    acSzrhVoApi:updata(sData.data.szrh)
                    if sData.data.szrh.reward then
                        FormatItem2(sData.data.szrh.reward,true,true)
                    end
                    self:updateBar()
                end
            end
            socketHelper:szrh_receive(cb)
        end
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-80,G_isIPad(G_SH-240,G_SH-250)),"","ac_szrh_box.png","ac_szrh_box.png",boxCb,{anchorCcp=ccp(0.5,0.5),childNum=5})

    self.boxEff = G_addOneEff(self.bgLayer,ccp(G_SW-80,G_isIPad(G_SH-240,G_SH-250)),10,"signTotal_light",{{anchorCcp=ccp(0.5,0.5)},startIdx=0,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    self.boxEff:setVisible(self.curNum >= self.maxNum)

    local log = function()
        if G_checkClickEnable()==false then
            do return end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local cjLog = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.log then
                local record={}
                for k,v in pairs(sData.data.log) do
                    local times1 = 0
                    local times2 = 0
                    local times3 = 0
                    local reward = {}
                    for k1,v1 in pairs(v[3]) do
                        table.insert(reward,FormatItem(v1,nil,true)[1])
                    end
                    local color = {G_ColorWhite}
                    local titleS = ""
                    if v[1] == 1 then
                        titleS = getlocal("ac_szrh_dc")
                    elseif v[1] == 10 then
                        titleS = getlocal("ac_szrh_slc")
                    end
                    table.insert(record,{award=reward,desc=titleS,time=v[4],colorTb=color})
                end
                local function confirmHandler()
                end
                require "luascript/script/game/scene/gamedialog/activityAndNote/acMingjiangpeiyangSmallDialog"
                acMingjiangpeiyangSmallDialog:showRewardsRecordDialog("TankInforPanel.png",CCSizeMake(550,G_VisibleSizeHeight-300),CCRect(130, 50, 1, 1),getlocal("activity_customLottery_RewardRecode"),record,false,self.layerNum+1,confirmHandler,true,10)
            end
        end
        socketHelper:szrh_getlog(cjLog)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-50,180),"","ac_szrh_log.png","ac_szrh_log.png",log,{anchorCcp=ccp(0.5,0.5)})

    self.tri1 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-416,G_SH-516)),"ac_szrh_tri1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.tri2 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-391,G_SH-491)),"ac_szrh_tri2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

    self.circ1_1 = G_addSp(self.bgLayer,ccp(160,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_circ1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.circ1_2 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-560,G_SH-660)),"ac_szrh_circ1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.circ1_3 = G_addSp(self.bgLayer,ccp(480,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_circ1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.circ2_1 = G_addSp(self.bgLayer,ccp(160,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_circ2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.circ2_2 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-560,G_SH-660)),"ac_szrh_circ2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.circ2_3 = G_addSp(self.bgLayer,ccp(480,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_circ2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numSp1_1 = G_addSp(self.bgLayer,ccp(480,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_num1_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numSp1_2 = G_addSp(self.bgLayer,ccp(160,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_num1_2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numSp1_3 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-560,G_SH-660)),"ac_szrh_num1_3.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numSp2_1 = G_addSp(self.bgLayer,ccp(480,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_num2_1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numSp2_2 = G_addSp(self.bgLayer,ccp(160,G_isIPad(G_SH-300,G_SH-400)),"ac_szrh_num2_2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numSp2_3 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-560,G_SH-660)),"ac_szrh_num2_3.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

    self.center1 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-381,G_SH-481)),"ac_szrh_center1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.center2 = G_addSp(self.bgLayer,ccp(320,G_isIPad(G_SH-381,G_SH-481)),"ac_szrh_center2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

    G_addItem(self.bgLayer,self.layerNum,ccp(320,G_isIPad(G_SH-381,G_SH-481)),80,FormatItem(cfg.shopProp)[1],{anchorCcp=ccp(0.5,0.5),childNum=5,isShowNum=true,isNoBg=true})

    self.ffmode = false
    if G_commonStringCheck2("ac_szrh_ffmode") == "1" then
        self.ffmode = true
    end

    G_addSp(self.bgLayer,ccp(320,280),"ac_szrh_numBg.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

    self.numBlock1 = G_addSp(self.bgLayer,ccp(80,280),"ac_szrh_numNode1.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numBlock2 = G_addSp(self.bgLayer,ccp(240,280),"ac_szrh_numNode2.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numBlock3 = G_addSp(self.bgLayer,ccp(400,280),"ac_szrh_numNode3.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    self.numBlock4 = G_addSp(self.bgLayer,ccp(560,280),"ac_szrh_numNode4.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    local x1 = G_addSp(self.bgLayer,ccp(160,280),"ac_szrh_cheng.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    local x2 = G_addSp(self.bgLayer,ccp(320,280),"ac_szrh_cheng.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
    G_addSp(self.bgLayer,ccp(480,280),"ac_szrh_dy.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})

    self:addNum(self.numBlock1,0)
    self:addNum(self.numBlock2,0)
    self:addNum(self.numBlock3,0)
    self:addNum(self.numBlock4,0)

    G_addLb(self.bgLayer,ccp(320,200),getlocal("ac_szrh_desc"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5),fColor=ccc3(229,199,119)})
    
    local ffCheck = function()
        if self.ffmode == false then
            self.ffmode = true
            G_commonStringSave2("ac_szrh_ffmode","1")
        else
            self.ffmode = false
            G_commonStringSave2("ac_szrh_ffmode","0")
        end
        self:updateBtn()
        self:changeMode()
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(280,160),"","newUI_select2.png","newUI_select2.png",ffCheck,{anchorCcp=ccp(1,0.5)})
    self.ffSp = G_addSp(self.bgLayer,ccp(280,160),"newUI_select1.png",{anchorCcp=ccp(1,0.5),noTouch=true})
    G_addLb(self.bgLayer,ccp(290,160),getlocal("ac_szrh_ffmode"),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    self.icondc1 = G_addItem(self.bgLayer,self.layerNum,ccp(140,120),50,FormatItem(cfg.drawProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true,isShowTip=false})
    self.icondc2 = G_addItem(self.bgLayer,self.layerNum,ccp(140,120),50,FormatItem(cfg.drawProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true,isShowTip=false})
    self.dcLb = G_addLb(self.bgLayer,ccp(180,120),"x1",20,{anchorCcp=ccp(0,0.5)})

    self.iconslc1 = G_addItem(self.bgLayer,self.layerNum,ccp(460,120),50,FormatItem(cfg.drawProp1)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true,isShowTip=false})
    self.iconslc2 = G_addItem(self.bgLayer,self.layerNum,ccp(460,120),50,FormatItem(cfg.drawProp2)[1],{anchorCcp=ccp(0.5,0.5),isNoBg=true,isShowTip=false})
    self.slcLb = G_addLb(self.bgLayer,ccp(500,120),"x10",20,{anchorCcp=ccp(0,0.5)})

    local danchou = function()
        if self.ffmode then
            if self.item2 < 1 then
                getway2()
                do return end
            end
        else
            if self.item1 < 1 then
                getway1()
                do return end
            end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.szrh then
                acSzrhVoApi:updata(sData.data.szrh)
                local vo = acSzrhVoApi:getAcVo()

                self.item1 = vo.p1
                self.item2 = vo.p2
                self.item1Lb:setString(""..self.item1)
                self.item2Lb:setString(""..self.item2)

                local cb1 = function()
                    self:updateBtn()
                    self:updateBar()
                    if sData.data.szrh.reward then
                        FormatItem2(sData.data.szrh.reward,true,true)
                    end

                    local nums = sData.data.szrh.client[1]

                    -- self:addNum(self.numSp1,nums[1])
                    -- self:addNum(self.numSp2,nums[2])
                    -- self:addNum(self.numSp3,nums[3])
                    self:addNum(self.numBlock1,nums[1])
                    self:addNum(self.numBlock2,nums[2])
                    self:addNum(self.numBlock3,nums[3])
                    self:addNum(self.numBlock4,nums[1] * nums[2] * nums[3])
                    self:changeMode()
                end
                self:addEff(1,sData.data.szrh.client,cb1)

                if self.ffmode then
                    G_dadian2("ac_szrh_dc2",1)
                else
                    G_dadian2("ac_szrh_dc1",1)
                end
            end
        end
        socketHelper:szrh_lottery(1,self.ffmode and 2 or 1,cb)
    end
    local slc = function()
        if self.ffmode then
            if self.item2 < 10 then
                getway2()
                do return end
            end
        else
            if self.item1 < 10 then
                getway1()
                do return end
            end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.szrh then
                acSzrhVoApi:updata(sData.data.szrh)
                local vo = acSzrhVoApi:getAcVo()

                self.item1 = vo.p1
                self.item2 = vo.p2
                self.item1Lb:setString(""..self.item1)
                self.item2Lb:setString(""..self.item2)
                
                local cb1 = function()
                    self:updateBtn()
                    self:updateBar()
                    if sData.data.szrh.reward then
                        FormatItem2(sData.data.szrh.reward,true,true)
                    end

                    for i=1,10,1 do
                        local nums = sData.data.szrh.client[i]

                        -- self:addNum(self.numSp1,nums[1])
                        -- self:addNum(self.numSp2,nums[2])
                        -- self:addNum(self.numSp3,nums[3])
                        self:addNum(self.numBlock1,nums[1])
                        self:addNum(self.numBlock2,nums[2])
                        self:addNum(self.numBlock3,nums[3])
                        self:addNum(self.numBlock4,nums[1] * nums[2] * nums[3])
                    end
                    self:changeMode()
                end
                self:addEff(2,sData.data.szrh.client,cb1)

                if self.ffmode then
                    G_dadian2("ac_szrh_slc2",1)
                else
                    G_dadian2("ac_szrh_slc1",1)
                end
            end
        end
        socketHelper:szrh_lottery(10,self.ffmode and 2 or 1,cb)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(160,60),getlocal("ac_szrh_dc"),"newUI_btn7.png","newUI_btn7.png",danchou,{anchorCcp=ccp(0.5,0.5)})
    G_addBtn(self.bgLayer,self.layerNum,ccp(480,60),getlocal("ac_szrh_slc"),"newUI_btn8.png","newUI_btn8.png",slc,{anchorCcp=ccp(0.5,0.5)})

    self:updateBtn()
    self:changeMode()

    local maskBkg = LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png", CCRect(2, 2, 2, 2), function()end)
    maskBkg:setContentSize(CCSizeMake(G_VisibleSizeWidth, G_VisibleSizeHeight - 160))
    maskBkg:setAnchorPoint(ccp(0, 0))
    maskBkg:setPosition(ccp(9999, 20))
    maskBkg:setOpacity(200)
    self.bgLayer:addChild(maskBkg, 30)
    maskBkg:setTouchPriority(-(self.layerNum - 1) * 20 - 15)
    maskBkg:setIsSallow(true)
    self.maskBkg = maskBkg
    
    local maskLb = GetTTFLabel(getlocal("activity_over"), 30)
    maskLb:setAnchorPoint(ccp(0.5, 0.5))
    maskLb:setColor(G_ColorRed)
    maskLb:setPosition(ccp(maskBkg:getContentSize().width * 0.5, maskBkg:getContentSize().height * 0.5))
    maskBkg:addChild(maskLb)

    local isStop = acSzrhVoApi:isOver()
    if isStop == true then
        self.maskBkg:setPosition(ccp(0, 20))
    else
        self.maskBkg:setPosition(ccp(9999, 20))
    end
end

function acSzrhTab1:updateBtn()
    local vo = acSzrhVoApi:getAcVo()
    local cfg = acSzrhVoApi:getCfg()
    
    local curItem = 0
    if self.ffmode then
        self.icondc1:setVisible(false)
        self.iconslc1:setVisible(false)
        self.icondc2:setVisible(true)
        self.iconslc2:setVisible(true)
        curItem = self.item2
    else
        self.icondc1:setVisible(true)
        self.iconslc1:setVisible(true)
        self.icondc2:setVisible(false)
        self.iconslc2:setVisible(false)
        curItem = self.item1
    end
    if curItem < 1 then
        self.dcLb:setColor(G_ColorRed)
        self.slcLb:setColor(G_ColorRed)
    elseif curItem < 10 then
        self.dcLb:setColor(G_ColorWhite)
        self.slcLb:setColor(G_ColorRed)
    else
        self.dcLb:setColor(G_ColorWhite)
        self.slcLb:setColor(G_ColorWhite)
    end
end

function acSzrhTab1:updateBar()
    local vo = acSzrhVoApi:getAcVo()
    local cfg = acSzrhVoApi:getCfg()
    
    self.curNum = vo.jd or 0
    for i=1,vo.gotjd,1 do
        local curNeed
        if i > #cfg.rewardkList then
            curNeed = cfg.needNum2
        elseif i == 1 then
            curNeed = cfg.rewardkList[1].needNum
        else
            curNeed = cfg.rewardkList[i].needNum - cfg.rewardkList[i-1].needNum 
        end
        if self.curNum < curNeed then
            break
        end
        self.curNum = self.curNum - curNeed
    end
    
    local stage = vo.gotjd+1
    if stage > #cfg.rewardkList then
        self.maxNum = cfg.needNum2
    else
        if stage == 1 then
            self.maxNum = cfg.rewardkList[stage].needNum
        else
            self.maxNum = cfg.rewardkList[stage].needNum - cfg.rewardkList[stage-1].needNum
        end
    end

    self.proSp:setScaleX(math.min(self.curNum / self.maxNum, 1))
    self.proLb:setString(self.curNum .."/".. self.maxNum)

    self.boxEff:setVisible(self.curNum >= self.maxNum)
end

function acSzrhTab1:changeMode()
    local vo = acSzrhVoApi:getAcVo()
    local cfg = acSzrhVoApi:getCfg()
    local range1,range2,range3 = cfg.range1,cfg.range2,cfg.range3
    if self.ffmode then
        range1,range2,range3 = cfg.range4,cfg.range5,cfg.range6
        self.numSp1_1:setVisible(false)
        self.numSp1_2:setVisible(false)
        self.numSp1_3:setVisible(false)
        self.numSp2_1:setVisible(true)
        self.numSp2_2:setVisible(true)
        self.numSp2_3:setVisible(true)
        self.tri1:setVisible(false)
        self.tri2:setVisible(true)
        self.circ1_1:setVisible(false)
        self.circ1_2:setVisible(false)
        self.circ1_3:setVisible(false)
        self.circ2_1:setVisible(true)
        self.circ2_2:setVisible(true)
        self.circ2_3:setVisible(true)
        self.numSp1 = self.numSp2_1
        self.numSp2 = self.numSp2_2
        self.numSp3 = self.numSp2_3
        self.ffSp:setVisible(true)
        self.center1:setVisible(false)
        self.center2:setVisible(true)
    else
        self.numSp1_1:setVisible(true)
        self.numSp1_2:setVisible(true)
        self.numSp1_3:setVisible(true)
        self.numSp2_1:setVisible(false)
        self.numSp2_2:setVisible(false)
        self.numSp2_3:setVisible(false)
        self.tri1:setVisible(true)
        self.tri2:setVisible(false)
        self.circ1_1:setVisible(true)
        self.circ1_2:setVisible(true)
        self.circ1_3:setVisible(true)
        self.circ2_1:setVisible(false)
        self.circ2_2:setVisible(false)
        self.circ2_3:setVisible(false)
        self.numSp1 = self.numSp1_1
        self.numSp2 = self.numSp1_2
        self.numSp3 = self.numSp1_3
        self.ffSp:setVisible(false)
        self.center1:setVisible(true)
        self.center2:setVisible(false)
    end
    self:addNum(self.numSp1,range1[1],range1[2])
    self:addNum(self.numSp2,range2[1],range2[2])
    self:addNum(self.numSp3,range3[1],range3[2])
end

function acSzrhTab1:addNum(parent,num,num2)
    parent:removeAllChildrenWithCleanup(true)
    local centerW = G_getW(parent)/2
    local centerH = G_getH(parent)/2
    if num2 then--有2个数，显示范围
        if num2 >= 10 then
            local a = math.floor(num/10)
            local b = num % 10
            local a2 = math.floor(num2/10)
            local b2 = num2 % 10
            if num >= 10 then
                G_addSp(parent,ccp(centerW-60,centerH),"ac_szrh_"..a..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
                G_addSp(parent,ccp(centerW-30,centerH),"ac_szrh_"..b..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
                G_addSp(parent,ccp(centerW,centerH),"ac_szrh_to.png",{anchorCcp=ccp(0.5,0.5)})
                G_addSp(parent,ccp(centerW+30,centerH),"ac_szrh_"..a2..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
                G_addSp(parent,ccp(centerW+60,centerH),"ac_szrh_"..b2..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
            elseif num < 10 then
                G_addSp(parent,ccp(centerW-45,centerH),"ac_szrh_"..num..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
                G_addSp(parent,ccp(centerW-15,centerH),"ac_szrh_to.png",{anchorCcp=ccp(0.5,0.5)})
                G_addSp(parent,ccp(centerW+15,centerH),"ac_szrh_"..a2..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
                G_addSp(parent,ccp(centerW+45,centerH),"ac_szrh_"..b2..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
            end
        else
            G_addSp(parent,ccp(centerW-30,centerH),"ac_szrh_"..num..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
            local to = G_addSp(parent,ccp(centerW,centerH),"ac_szrh_to.png",{anchorCcp=ccp(0.5,0.5)})
            if num == 1 then
                to:setPositionX(centerW - 3)
            end
            G_addSp(parent,ccp(centerW+30,centerH),"ac_szrh_"..num2..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
        end
    else--1个数，显示数本身
        if num >= 100 then
            local a = math.floor(num / 100)
            local b = math.floor((num % 100) / 10)
            local c = num % 10
            G_addSp(parent,ccp(centerW-30,centerH),"ac_szrh_"..a..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
            G_addSp(parent,ccp(centerW,centerH),"ac_szrh_"..b..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
            G_addSp(parent,ccp(centerW+30,centerH),"ac_szrh_"..c..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
        elseif num >= 10 then
            local a = math.floor(num/10)
            local b = num % 10
            G_addSp(parent,ccp(centerW-15,centerH),"ac_szrh_"..a..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
            G_addSp(parent,ccp(centerW+15,centerH),"ac_szrh_"..b..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
        else
            G_addSp(parent,ccp(centerW,centerH),"ac_szrh_"..num..".png",{anchorCcp=ccp(0.5,0.5),noTouch=true,scale=0.6})
        end
    end
end

function acSzrhTab1:addEff(type,numList,cb)
    local stopAction = function()
        self.animLayer:stopAllActions()
        self.animLayer:removeFromParentAndCleanup(true)
        if cb then
            cb()
        end
    end
    self.animLayer = G_addScale9Sp(self.bgLayer,ccp(0,0),"BlackAlphaBg.png",CCRect(1,1,1,1),CCSizeMake(G_SW,G_SH),{anchorCcp=ccp(0,0),opacity=1,callFun=stopAction,layerNum=self.layerNum+1,touchNum=10})
    
    local arrList = CCArray:create()
    local stopFunc = CCCallFunc:create(stopAction)

    self.numSp1:removeAllChildrenWithCleanup(true)
    self.numSp2:removeAllChildrenWithCleanup(true)
    self.numSp3:removeAllChildrenWithCleanup(true)
    self.numBlock1:removeAllChildrenWithCleanup(true)
    self.numBlock2:removeAllChildrenWithCleanup(true)
    self.numBlock3:removeAllChildrenWithCleanup(true)
    self.numBlock4:removeAllChildrenWithCleanup(true)

    G_addOneEff(self.animLayer,ccp(320,G_isIPad(G_SH-381,G_SH-481)),10,"ac_szrh_midEff",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    for k,v in pairs(numList) do
        local showUpNum = function(num,pos)
            if num >= 10 then
                local num1 = G_addSp(self.animLayer,ccp(pos.x-15,pos.y),"ac_szrh_"..math.floor(num/10)..".png",{anchorCcp=ccp(0.5,0.5),scale=0})
                local num2 = G_addSp(self.animLayer,ccp(pos.x+15,pos.y),"ac_szrh_"..(num%10)..".png",{anchorCcp=ccp(0.5,0.5),scale=0})
                local sc1_1 = CCScaleTo:create(0.2,0.66)
                local sc1_2 = CCScaleTo:create(0.2,0.66)
                local sc2_1 = CCScaleTo:create(0.55,0.6)
                local sc2_2 = CCScaleTo:create(0.55,0.6)
                local seq1 = CCSequence:createWithTwoActions(sc1_1,sc2_1)
                local seq2 = CCSequence:createWithTwoActions(sc1_2,sc2_2)
                num1:runAction(seq1)
                num2:runAction(seq2)
            else
                local num = G_addSp(self.animLayer,pos,"ac_szrh_"..num..".png",{anchorCcp=ccp(0.5,0.5),scale=0})
                local sc1 = CCScaleTo:create(0.2,0.66)
                local sc2 = CCScaleTo:create(0.55,0.6)
                local seq = CCSequence:createWithTwoActions(sc1,sc2)
                num:runAction(seq)
            end
        end
        local showDownNum = function(num,pos)
            if num >= 10 then
                local num1 = G_addSp(self.animLayer,ccp(pos.x-15,pos.y),"ac_szrh_"..math.floor(num/10)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.3,opacity=0})
                local num2 = G_addSp(self.animLayer,ccp(pos.x+15,pos.y),"ac_szrh_"..(num%10)..".png",{anchorCcp=ccp(0.5,0.5),scale=0.3,opacity=0})
                local sc1 = CCScaleTo:create(0.1,0.6)
                local fade1 = CCFadeTo:create(0.1,255)
                local sc2 = CCScaleTo:create(0.1,0.6)
                local fade2 = CCFadeTo:create(0.1,255)
                local spw1 = CCSpawn:createWithTwoActions(sc1,fade1)
                local spw2 = CCSpawn:createWithTwoActions(sc2,fade2)
                num1:runAction(spw1)
                num2:runAction(spw2)
            else
                local num = G_addSp(self.animLayer,pos,"ac_szrh_"..num..".png",{anchorCcp=ccp(0.5,0.5),scale=0.3})
                local sc = CCScaleTo:create(0.1,0.6)
                local fade = CCFadeTo:create(0.1,255)
                local spw = CCSpawn:createWithTwoActions(sc,fade)
                num:runAction(spw)
            end
        end
        local greenRand = CCCallFunc:create(function ()
            G_addOneEff(self.animLayer,ccp(480,G_isIPad(G_SH-300,G_SH-400)),10,"ac_szrh_greenRand",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del1 = CCDelayTime:create(0.7)
        local greenStop = CCCallFunc:create(function ()
            G_addOneEff(self.animLayer,ccp(480,G_isIPad(G_SH-300,G_SH-400)),7,"ac_szrh_greenStop",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            showUpNum(v[1],ccp(480,G_isIPad(G_SH-300,G_SH-400)))
        end)
        local del2 = CCDelayTime:create(0.5)
        local greenShow = CCCallFunc:create(function ()
            showDownNum(v[1],ccp(80,280))
        end)
        local del3 = CCDelayTime:create(0.55)
        local blueRand = CCCallFunc:create(function ()
            G_addOneEff(self.animLayer,ccp(160,G_isIPad(G_SH-300,G_SH-400)),9,"ac_szrh_blueRand",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del4 = CCDelayTime:create(0.7)
        local blueStop = CCCallFunc:create(function ()
            G_addOneEff(self.animLayer,ccp(160,G_isIPad(G_SH-300,G_SH-400)),7,"ac_szrh_blueStop",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            showUpNum(v[2],ccp(160,G_isIPad(G_SH-300,G_SH-400)))
        end)
        local del5 = CCDelayTime:create(0.5)
        local blueShow = CCCallFunc:create(function ()
            showDownNum(v[2],ccp(240,280))
        end)
        local del6 = CCDelayTime:create(0.55)
        local redRand = CCCallFunc:create(function ()
            G_addOneEff(self.animLayer,ccp(320,G_isIPad(G_SH-560,G_SH-660)),9,"ac_szrh_redRand",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        local del7 = CCDelayTime:create(0.7)
        local redStop = CCCallFunc:create(function ()
            G_addOneEff(self.animLayer,ccp(320,G_isIPad(G_SH-560,G_SH-660)),7,"ac_szrh_redStop",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            showUpNum(v[3],ccp(320,G_isIPad(G_SH-560,G_SH-660)))
        end)
        local del8 = CCDelayTime:create(0.5)
        local redShow = CCCallFunc:create(function ()
            showDownNum(v[3],ccp(400,280))
        end)
        local del9 = CCDelayTime:create(0.55)
        local finalNum = CCCallFunc:create(function ()
            G_addOneEff(self.animLayer,ccp(560,280),10,"ac_szrh_finalEff",{anchorCcp=ccp(0.5,0.5),isOne=true,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            local num = v[1] * v[2] * v[3]
            if num >= 100 then
                local n1 = G_addSp(self.animLayer,ccp(530,280),"ac_szrh_"..math.floor(num/100)..".png",{anchorCcp=ccp(0.5,0.5),opacity=0,scale=0.6})
                local n2 = G_addSp(self.animLayer,ccp(560,280),"ac_szrh_"..math.floor((num%100)/10)..".png",{anchorCcp=ccp(0.5,0.5),opacity=0,scale=0.6})
                local n3 = G_addSp(self.animLayer,ccp(590,280),"ac_szrh_"..(num%10)..".png",{anchorCcp=ccp(0.5,0.5),opacity=0,scale=0.6})
                local del1 = CCDelayTime:create(0.15)
                local fade1 = CCFadeTo:create(0.2,255)
                local seq1 = CCSequence:createWithTwoActions(del1,fade1)
                n1:runAction(seq1)
                local del2 = CCDelayTime:create(0.15)
                local fade2 = CCFadeTo:create(0.2,255)
                local seq2 = CCSequence:createWithTwoActions(del2,fade2)
                n2:runAction(seq2)
                local del3 = CCDelayTime:create(0.15)
                local fade3 = CCFadeTo:create(0.2,255)
                local seq3 = CCSequence:createWithTwoActions(del3,fade3)
                n3:runAction(seq3)
            elseif num >= 10 then
                local n1 = G_addSp(self.animLayer,ccp(545,280),"ac_szrh_"..math.floor(num/10)..".png",{anchorCcp=ccp(0.5,0.5),opacity=0,scale=0.6})
                local n2 = G_addSp(self.animLayer,ccp(575,280),"ac_szrh_"..(num%10)..".png",{anchorCcp=ccp(0.5,0.5),opacity=0,scale=0.6})
                local del1 = CCDelayTime:create(0.15)
                local fade1 = CCFadeTo:create(0.2,255)
                local seq1 = CCSequence:createWithTwoActions(del1,fade1)
                n1:runAction(seq1)
                local del2 = CCDelayTime:create(0.15)
                local fade2 = CCFadeTo:create(0.2,255)
                local seq2 = CCSequence:createWithTwoActions(del2,fade2)
                n2:runAction(seq2)
            else
                local n1 = G_addSp(self.animLayer,ccp(560,280),"ac_szrh_"..num..".png",{anchorCcp=ccp(0.5,0.5),opacity=0,scale=0.6})
                local del1 = CCDelayTime:create(0.15)
                local fade1 = CCFadeTo:create(0.2,255)
                local seq1 = CCSequence:createWithTwoActions(del1,fade1)
                n1:runAction(seq1)
            end
        end)
        local del10 = CCDelayTime:create(1)
        local reset = CCCallFunc:create(function ()
            self.animLayer:removeAllChildrenWithCleanup(true)
            G_addOneEff(self.animLayer,ccp(320,G_isIPad(G_SH-381,G_SH-481)),10,"ac_szrh_midEff",{anchorCcp=ccp(0.5,0.5),isOne=false,blendInfo={GL_SRC_ALPHA,GL_ONE}})
        end)
        arrList:addObject(greenRand)
        arrList:addObject(del1)
        arrList:addObject(greenStop)
        arrList:addObject(del2)
        arrList:addObject(greenShow)
        arrList:addObject(del3)
        arrList:addObject(blueRand)
        arrList:addObject(del4)
        arrList:addObject(blueStop)
        arrList:addObject(del5)
        arrList:addObject(blueShow)
        arrList:addObject(del6)
        arrList:addObject(redRand)
        arrList:addObject(del7)
        arrList:addObject(redStop)
        arrList:addObject(del8)
        arrList:addObject(redShow)
        arrList:addObject(del9)
        arrList:addObject(finalNum)
        arrList:addObject(del10)
        arrList:addObject(reset)
    end
    arrList:addObject(stopFunc)
    local sequence = CCSequence:create(arrList)
    self.animLayer:runAction(sequence)
end