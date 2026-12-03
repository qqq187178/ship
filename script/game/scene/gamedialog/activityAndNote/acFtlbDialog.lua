acFtlbDialog = commonDialog:new()

function acFtlbDialog:new()
    local nc = {}
    setmetatable(nc, self)
    self.__index = self
    
    self.bgLayer = nil
    self.layerNum = nil
    
    G_ap("public/acFtlb/acFtlbImage")
    G_ap("public/acFtlb/acFtlbShipImage_v"..acFtlbVoApi:getVersionId())
    return nc;
end

function acFtlbDialog:initTableView()
    local function callback(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true then
            local acVo = acFtlbVoApi:getAcVo()
            acVo:updateSpecialData(sData.data.ftlb)
            self:initTitle()
        end
    end
    socketHelper:ftlb_refresh(callback)
    -- self:initTitle()
end

function acFtlbDialog:initTitle()
    self.panelLineBg:setVisible(false)
    self.backGround = G_addSp_noPlist(self.bgLayer,"public/acFtlb/acFtlb_bg.png",ccp(0,G_SH-80),{anchorCcp=ccp(0,1)})

    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg
    print(vo.st)
    print(vo.et)
    local timeStr = activityVoApi:getActivityTimeStr(vo.st, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-80),getlocal("activity_timeLabel"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-100),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-50, G_SH-100), 4, "ac_ftlb_info",{anchorCcp=ccp(0.5,0.5)})


    local djClickFunc = function()
        self.selectedBox = 5
        self:updateItemList()
    end
    self.ftBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW/2,G_SH/2+150),"","ac_ftlb_ft.png","ac_ftlb_ft.png",djClickFunc,{anchorCcp=ccp(0.5,0.5)})
    self.fullSp = G_addSp(self.bgLayer,ccp(G_SW/2,G_SH/2+150),"ac_ftlb_ftfull.png",{anchorCcp=ccp(0.5,0.5)})
    self.fullSp:setVisible(false)
    
    self.effectSp = CCSprite:createWithSpriteFrameName("ac_ftlb_light_1.png")
    self.effectSp:setAnchorPoint(ccp(0,0))
    self.effectSp:setPosition(ccp(-50,-50))
    self.effectSp:setScale(1/0.4)
    self.fullSp:addChild(self.effectSp)
    local repearForever1 = G_getImageSequenceAnimate("ac_ftlb_light_", 1, 10, 1 / 10, true)
    self.effectSp:runAction(repearForever1)
    self.effectSp:setVisible(false)


    local boxPosTb = {
        ccp(50,255),
        ccp(40,25),
        ccp(400,375),
        ccp(430,175)
    }
    local boxPosTb2 = {
        ccp(10,255),
        ccp(10,25),
        ccp(455,375),
        ccp(460,135)
    }
    local spPosTb = {
        ccp(130,175),
        ccp(145,105),
        ccp(255,245),
        ccp(350,285),
    }
    if acFtlbVoApi:getVersionId() == 2 then
        spPosTb[2].x = spPosTb[2].x + 29
    end
    self.lightList = {}
    for k,v in pairs(boxPosTb) do
        G_addSp(self.ftBtn,boxPosTb[k],"ac_ftlb_box"..k.."d.png",{anchorCcp=ccp(0.5,0.5)})
        local light = G_addSp(self.ftBtn,boxPosTb[k],"ac_ftlb_box"..k.."dl.png",{anchorCcp=ccp(0.5,0.5)})
        self.lightList[k] = light
        local boxClickFunc = function()
            self.selectedBox = k
            self:updateItemList()
        end
        G_addBtn(self.ftBtn,self.layerNum,boxPosTb2[k],"","ac_ftlb_part"..k..".png","ac_ftlb_part"..k..".png",boxClickFunc,{anchorCcp=ccp(0.5,0.5)})
    end

    self.spList = {}
    for k,v in pairs(spPosTb) do
        local oneSp = G_addSp(self.ftBtn,spPosTb[k],"ac_ftlb_yy"..k..".png",{anchorCcp=ccp(0.5,0.5)})
        oneSp:setVisible(true)
        self.spList[k] = oneSp
    end
    self:updateFtPic()

    self.lbContentBg = G_addSp(self.bgLayer,ccp(G_SW/2,300),"ac_ftlb_rewardBg.png",{anchorCcp=ccp(0.5,0.5)})

    self.boxTitle = G_addLb(self.bgLayer,ccp(G_SW/2,360),"",20,{anchorCcp=ccp(0.5,0.5)})

    G_addSp(self.bgLayer,ccp(0,150),"ac_ftlb_zkdi.png",{anchorCcp=ccp(0,0)})
    self.dkjImgTb = {}
    self.dkjNumTb = {}
    self.dkjBtnTb = {}
    self.dkjCheckedTb = {}
    local initX = 100
    local initY = 170
    self.dkjTypeNum = #cfg.discount.ftlb
    for i=1,self.dkjTypeNum,1 do
        local num1 = 0
        if vo and vo.myDkj then
            num1 = vo.myDkj[i]
        end
        -- local img = G_addSp(self.bgLayer,ccp(initX,initY),"ac_ftlb_p"..(i+5)..".png",{anchorCcp=ccp(0,0)
        local img
        local disCount = FormatItem(cfg.discount)
        for k,v in pairs(disCount) do
            if k == i then
                img = G_addItem(self.bgLayer,self.layerNum,ccp(initX,initY),60,v,{anchorCcp=ccp(0,0),isNoBg=true})
            end
        end
        local num = G_addLb(self.bgLayer,ccp(initX+65,initY+15),"x"..num1,20,{anchorCcp=ccp(0,0)})
        local dkjSelected = function()
            self:changeDkjSelected(i)
        end
        local btnDkj = G_addBtn(self.bgLayer,self.layerNum,ccp(initX-25,initY+25),"","ac_ftlb_checkbox0_v2.png","ac_ftlb_checkbox0_v2.png",dkjSelected,{anchorCcp=ccp(0.5,0.5)})
        local checked = G_addSp(self.bgLayer,ccp(initX-25,initY+25),"ac_ftlb_checkbox1_v2.png",{anchorCcp=ccp(0.5,0.5)})
        checked:setVisible(false)
        self.dkjImgTb[i]=img
        self.dkjNumTb[i]=num
        self.dkjBtnTb[i]=btnDkj
        self.dkjCheckedTb[i]=checked
        initX = initX+(600/self.dkjTypeNum)
    end
    self.getBigRewardStr = G_addWrapLb(self.bgLayer,ccp(G_SW/2,initY+35),getlocal("ac_ftlb_dj_info"),G_getLS(20,16),500,{anchorCcp=ccp(0.5,1),lbType="center"})
    self.getBigRewardStr:setVisible(false)

    local buyFunc = function()
        self:buyBox()
    end

    local num1 = 0
    if vo and vo.gotBig then
        num1 = 1
    end
    local num2 = 1
    self.buyCountLb = G_addLb(self.bgLayer,ccp(G_SW/2,140),num1.."/"..num2,20,{anchorCcp=ccp(0.5,0.5)})
    self.buyStr = getlocal("ac_zjzb_lb8")
    self.buyBtn,self.menu,self.buyBtnStr = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW/2,100),self.buyStr,"newUI_btn1.png","newUI_btn1.png",buyFunc,{anchorCcp=ccp(0.5,0.5)})
    self.buyPic = G_addSp(self.bgLayer,ccp(G_SW/2-40,100),"ac_ftlb_p1.png",{anchorCcp=ccp(0.5,0.5)})
    self.buyPic:setScale(0.5)
    self.buyBtnStr:setPositionX(100)

    local myFtb = 0
    if vo and vo.myFtb then
        myFtb = vo.myFtb
    end
    local gotoTask = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acFtlbTaskDialog"
        local openDialog=acFtlbTaskDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 720),self)
        sceneGame:addChild(sd,self.layerNum+1)   
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-190,100),"","ac_ftlb_Ftbdi.png","ac_ftlb_Ftbdi.png",gotoTask,{anchorCcp=ccp(0,0.5)})
    self.myFtbLb = G_addLb(self.bgLayer,ccp(G_SW-150,100),myFtb,20,{anchorCcp=ccp(0,0.5)})
    local ftbIcon = G_addSp(self.bgLayer,ccp(G_SW-180,100),"ac_ftlb_p1.png",{anchorCcp=ccp(0.5,0.5)})
    ftbIcon:setScale(0.5)
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-70,100),"","newUI_plus1.png","newUI_plus1.png",gotoTask,{scale=0.5,anchorCcp=ccp(0,0.5)})
    self.redPoint = G_addSp(self.bgLayer,ccp(G_SW-50,110),"newNumBg.png",{anchorCcp = ccp(0.5,0.5)})
    self.redPoint:setVisible(false)

    self.selectedBox = 1
    self.selectedDkj = 0
    self:updateItemList()
    self:updateRp()
end

function acFtlbDialog:changeDkjSelected(idx)
    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg
    if cfg.shopList[self.selectedBox].bagPrice < cfg.discountList[idx].discountLimit then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ftlb_bmzdkjsytj",{cfg.discountList[idx].discountLimit}),28)
        return
    elseif vo and vo.myDkj and vo.myDkj[idx]<=0 then
        smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_ftlb_dkjbz"),28)
        return
    end
    for i=1,self.dkjTypeNum,1 do
        if i==idx then
            if self.selectedDkj ~= idx then
                self.dkjCheckedTb[i]:setVisible(true)
                self.selectedDkj = idx
            else
                self.dkjCheckedTb[i]:setVisible(false)
                self.selectedDkj = 0
            end 
        else
            self.dkjCheckedTb[i]:setVisible(false)
        end
    end
    local price = cfg.shopList[self.selectedBox].bagPrice
    if self.selectedDkj > 0 and price >= cfg.discountList[self.selectedDkj].discountLimit then
        price = price - cfg.discountList[self.selectedDkj].discountNum
    end
    self.buyBtnStr:setString(""..price)
    self.buyBtnStr:setPositionX(100)
    if vo and vo.myFtb and vo.myFtb<price then
        self.buyBtnStr:setColor(G_ColorRed)
    else
        self.buyBtnStr:setColor(G_ColorWhite)
    end
end

function acFtlbDialog:toggleDkj(show)
    self.selectedDkj = 0
    local vo = acFtlbVoApi:getAcVo()
    for i=1,self.dkjTypeNum,1 do
        self.dkjImgTb[i]:setVisible(show)
        self.dkjNumTb[i]:setVisible(show)
        self.dkjBtnTb[i]:setVisible(show)
        self.dkjCheckedTb[i]:setVisible(false)
        if show then
            if vo and vo.myDkj then
                self.dkjNumTb[i]:setString("x"..vo.myDkj[i])
            end
        end
    end
    self.getBigRewardStr:setVisible(not show)
end

function acFtlbDialog:buyBox()
    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg
    if self.buyState == 1 then
        local myFtb = 0
        if vo and vo.myFtb then
            myFtb = vo.myFtb
        end
        local price = cfg.shopList[self.selectedBox].bagPrice
        if self.selectedDkj > 0 and price >= cfg.discountList[self.selectedDkj].discountLimit then
            price = price - cfg.discountList[self.selectedDkj].discountNum
        end
        if myFtb < price then
            require "luascript/script/game/scene/gamedialog/activityAndNote/acFtlbTaskDialog"
            local openDialog=acFtlbTaskDialog:new()
            local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 720),self)
            sceneGame:addChild(sd,self.layerNum+1)   
        else
            print("==================购买礼包"..self.selectedBox)
            local nilFunc = function()
                
            end
            local buyGift = function()
                local buyCb = function(fn,data)
                    local ret,sData=base:checkServerData(data)
                    if ret==true and sData.data.ftlb then
                        acFtlbVoApi:updateData(sData.data.ftlb) 
                        self:updateFtb()
                        self:updateFtPic()
                        self:updateItemList()
                        G_dadian2("ac_ftlb_buyBox"..self.selectedBox,vo.buyTimes[self.selectedBox])
                    end
                    if ret == true and sData.data.reward then
                        FormatItem2(sData.data.reward,false,true)
                    end
                end
                local d_idx = nil
                if self.selectedDkj>0 then
                    d_idx = self.selectedDkj
                end
                socketHelper:ftlb_shop(self.selectedBox,d_idx,buyCb)
            end
            smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),buyGift,getlocal("ac_ftlb_qdgm_title"),getlocal("ac_ftlb_qdgm_content",{price}),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("ac_ftlb_qrgm_btn"),"")
        end
    end
    if self.buyState == 3 then
        local djCallBack = function(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.ftlb then
                acFtlbVoApi:updateData(sData.data.ftlb) 
                self:updateFtb()
                self:updateItemList()
                G_dadian2("ac_ftlb_getDj",1)
            end
            if ret == true and sData.data.rewards then
                FormatItem2(sData.data.rewards,false,true)
            end
        end
        socketHelper:ftlb_getbigrewards(djCallBack)
    end
end

function acFtlbDialog:updateItemList()
    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg
    self.lbContentBg:removeAllChildrenWithCleanup(true)
    if self.selectedBox ~= 5 then
        local price = cfg.shopList[self.selectedBox].bagPrice
        self.buyBtnStr:setString(""..price)
        self.buyBtnStr:setPositionX(100)
        self.buyPic:setVisible(true)
        local num1 = 0
        if vo and vo.buyTimes then
            num1 = vo.buyTimes[self.selectedBox]
        end
        local num2 = cfg.shopList[self.selectedBox].buyLimit
        self.buyCountLb:setString(getlocal("ac_ftlb_xg")..(num2-num1).."/"..num2)
        self:toggleDkj(true)
        self.buyState = 1
        local myFtb = 0
        if vo and vo.myFtb then
            myFtb = vo.myFtb
        end
        self.buyBtn:setEnabled(true)
        if vo and vo.buyTimes[self.selectedBox] >= cfg.shopList[self.selectedBox].buyLimit then
            self.buyBtn:setEnabled(false)
        end
        if myFtb < price then
            self.buyBtnStr:setColor(G_ColorRed)
        else
            self.buyBtnStr:setColor(G_ColorWhite)
        end

        for k,v in pairs(self.lightList) do
            v:setVisible(k==self.selectedBox)
        end

        for i=1,#self.dkjNumTb,1 do
            self.dkjNumTb[i]:setString("x"..vo.myDkj[i])
        end

        self.boxTitle:setString(getlocal("ac_ftlb_boxTitle"..self.selectedBox.."_v"..acFtlbVoApi:getVersionId()))

        local reward
        if num1 == 0 then
            reward = FormatItem(cfg.shopList[self.selectedBox].firstR,nil,true)
        else
            reward = FormatItem(cfg.shopList[self.selectedBox].bagR,nil,true)
        end
        local initX = G_SW/2-45*(#reward-1)
        local initY = 60
        for k,v in pairs(reward) do
            local item = G_addItem(self.lbContentBg,self.layerNum,ccp(initX,initY),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,isShowTIp=true})
            initX = initX+90
        end
        if num1 == 0 then
            local initX = G_SW/2-45*(#reward-1)
            local initY = 60
            for k,v in pairs(reward) do
                if k <= cfg.shopList[self.selectedBox].firstNum then
                    G_addSp(self.lbContentBg,ccp(initX,initY+30),"ac_ftlb_firstDi.png",{anchorCcp=ccp(0.5,0.5)})
                    G_addLb(self.lbContentBg,ccp(initX,initY+30),getlocal("ac_ftlb_shouci"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
                end
                initX = initX+90
            end
        end
    else
        self.buyPic:setVisible(false)
        self.buyCountLb:setString("1/1")
        self:toggleDkj(false)
        self.buyState = 2
        if vo and vo.gotBig then
            self.buyState = 4
            self.buyCountLb:setString("0/1")
        elseif vo and vo.mySp~=nil then
            local allSp = true
            for i=1,4,1 do
                if acFtlbVoApi:checkIsHave(i)==false then
                    allSp = false
                    break
                end
            end
            if allSp then
                self.buyState = 3
            end
        end
        self.buyBtnStr:setColor(G_ColorWhite)
        self.boxTitle:setString(getlocal("ac_ftlb_boxTitle"))
        if self.buyState == 2 then
            self.buyBtn:setEnabled(false)
            self.buyBtnStr:setString(getlocal("ac_activeTask_btnLb"))
            self.fullSp:setVisible(false)
            self.effectSp:setVisible(false)
            self.buyBtnStr:setPositionX(G_getW(self.buyBtn)/2)
        elseif self.buyState == 3 then
            self.buyBtn:setEnabled(true)
            self.buyBtnStr:setString(getlocal("ac_activeTask_btnLb"))
            self.fullSp:setVisible(true)
            self.effectSp:setVisible(true)
            self.buyBtnStr:setPositionX(G_getW(self.buyBtn)/2)
        elseif self.buyState == 4 then
            self.buyBtn:setEnabled(false)
            self.buyBtnStr:setString(getlocal("activity_hadReward"))
            self.fullSp:setVisible(true)
            self.effectSp:setVisible(false)
            self.buyBtnStr:setPositionX(G_getW(self.buyBtn)/2)
        end
        local reward = FormatItem(cfg.big[1].bigReward)
        local initX = G_SW/2-45*(#reward-1)
        local initY = 60
        for k,v in pairs(reward) do
            local item = G_addItem(self.lbContentBg,self.layerNum,ccp(initX,initY),80,v,{anchorCcp=ccp(0.5,0.5),isShowNum=true,isShowTIp=true})
            initX = initX+90
        end
    end
end

function acFtlbDialog:updateFtb()
    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg
    if vo and vo.myFtb then
        self.myFtbLb:setString(vo.myFtb)
        if self.selectedBox ~= 5 then
            local price = cfg.shopList[self.selectedBox].bagPrice
            if vo.myFtb < price then
                self.buyBtnStr:setColor(G_ColorRed)
            else
                self.buyBtnStr:setColor(G_ColorWhite)
            end
        end
    end
end

function acFtlbDialog:updateFtPic()
    local vo = acFtlbVoApi:getAcVo()
    local getAll = true
    if vo and vo.mySp then
        for i=1,4,1 do
            -- print("i=======",i,acFtlbVoApi:checkIsHave(i))
            if acFtlbVoApi:checkIsHave(i)==true then
                self.spList[i]:setVisible(false)
            else
                self.spList[i]:setVisible(true)
                getAll = false
            end
        end
        if getAll then
            self.fullSp:setVisible(true)
            if vo.gotBig == false then
                self.effectSp:setVisible(true) 
            end
        end
    end
end

function acFtlbDialog:updateRp()
    local vo = acFtlbVoApi:getAcVo()
    local cfg = vo.acCfg
    local showRp = false
    if vo and vo.taskList then
        for i=1,#vo.taskList,1 do
            local curTaskCfg = cfg.taskList[i]
            local num1= 0
            local taskLimit = 999
            if curTaskCfg.taskLimit then
                taskLimit = curTaskCfg.taskLimit
            end
            if vo and vo.taskList then
                num1 = vo.taskList[curTaskCfg.index][1] - vo.taskList[curTaskCfg.index][2]*curTaskCfg.value--进度
            end
            local num2 = curTaskCfg.value--要求目标
            local rewardNum = math.min(math.floor(num1/num2),taskLimit)
            if num1 > num2 or (vo and vo.taskList and vo.taskList[curTaskCfg.index][2] >= taskLimit) then
                num1 = num2
            end
            if num1 < 0 then
                num1 = 0
            end
            if vo and vo.taskList and vo.taskList[curTaskCfg.index][2] >= taskLimit then

            elseif num1 >= num2 then
                showRp = true
            end
        end 
    end
    if showRp then
        self.redPoint:setVisible(true)
    else
        self.redPoint:setVisible(false)
    end
end

function acFtlbDialog:dispose()
    self.layerNum = nil
    self.bgLayer = nil
    G_rp("public/acFtlb/acFtlbImage")
    G_rp("public/acFtlb/acFtlbShipImage_v"..acFtlbVoApi:getVersionId())
end