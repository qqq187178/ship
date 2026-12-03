acZlcbDialog = commonDialog:new()

function acZlcbDialog:new(callBack)
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    G_ap("public/acZlcb")
    G_ap("public/achhjj")
    return nc
end

function acZlcbDialog:initTableView()
    local function realSwitchSubTab(fn, data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.zlcb then
            acZlcbVoApi:updateData(sData.data.zlcb)
            self:initTitle()
        end
    end
    socketHelper:zlcb_refresh(realSwitchSubTab)
    -- self:initTitle()
end

function acZlcbDialog:initTitle()
    local vo=acZlcbVoApi:getAcVo()
    local cfg=acZlcbVoApi:getCfg()

    local sy=G_VisibleSizeHeight-80
    local fontSize = G_getLS(20, 18)

    local timebg=G_addScale9Sp(self.bgLayer, ccp(G_VisibleSizeWidth / 2, sy -5), "acHhjj_kuang3.png", CCRect(15,23,1,1), CCSizeMake(G_VisibleSizeWidth - 40 , 60), {anchorCcp=ccp(0.5,1), childNum=2} )
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, timebg:getContentSize().height - 5), getlocal("activity_timeLabel"), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 1), lbType="center"})
    G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), acZlcbVoApi:getTimeStr(), fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
    -- G_addWrapLb(timebg, ccp(timebg:getContentSize().width/2, 5), "acZlcbVoApi:getTimeStr()", fontSize, timebg:getContentSize().width - 20, {anchorCcp=ccp(0.5, 0), lbType="center"})
    -- i
    G_addInfoBtn(timebg, self.layerNum, ccp(G_getW(timebg) - 25, G_getH(timebg)/2), 5, "ac_zlcb_info", {childNum=5, anchorCcp=ccp(1, 0.5), paramTb={}})
    timebg:setOpacity(0)

    local BottomBkg = G_addSp_noPlist(self.bgLayer,"public/ac_newBkg.jpg",ccp(0,0),{anchorCcp=ccp(0,0)})

    local bkg1Pic = "public/acZlcbBanner.jpg"
    local bkg1=G_addSp_noPlist(self.bgLayer, bkg1Pic, ccp(G_SW*0.5, sy), {anchorCcp=ccp(0.5,1)})

    local initX = G_SW - 240
    local initY = G_SH - 320

    -- local rewardBg = G_addSp(self.bgLayer,ccp(initX-30,initY),"ac_zlcb_phjl_bg.png",{anchorCcp=ccp(0,0.5)})
    local rewardBg = G_addScale9Sp(self.bgLayer,ccp(initX-110,initY),"ac_zlcb_phjl_bg.png",CCRect(0,0,0,0),CCSizeMake(350,80),{anchorCcp=ccp(0,0.5)})

    local rewardTb = FormatItem(cfg.showProp)
    for k,v in pairs(rewardTb) do
        G_addItem(self.bgLayer,self.layerNum,ccp(initX,initY),50,v,{anchorCcp=ccp(0.5,0.5),isShowNum=false})
        initX = initX + 60
    end

    local showPhb = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acZlcbPhbDialog"
        local openDialog=acZlcbPhbDialog:new()
        local sd = openDialog:init(self.layerNum+1, CCSizeMake(600, 850),self)
        sceneGame:addChild(sd,self.layerNum+1)
    end
    local btnPic = "ac_zlcb_btn_rank.png"
    local btnCallFun = showPhb
    local phbBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(initX+40,initY), "", btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=true})
    self.redPoint = G_addSp(phbBtn, ccp(50, 50), "newNumBg.png", {anchorCcp=ccp(0.5,0.5)})
    self.redPoint:setVisible(acZlcbVoApi:canReward())

    local len=#cfg.taskList
    local cellH=150
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), self.layerNum, CCSizeMake(G_SW, G_SH-360), callFun, callFun2, cellH, len)

    if self.panelLineBg ~= nil then
	    self.panelLineBg:setVisible(false)
    end
end

function acZlcbDialog:tvHandler(cell,idx,cellH)
    local acCfg = acZlcbVoApi:getCfg()
    local curTaskCfg = acCfg.taskList[idx+1]
    local taskLimit = 9999
    if curTaskCfg.limit then
        taskLimit = curTaskCfg.limit
    end
    local vo = acZlcbVoApi:getAcVo()
    local bgstr = "acZlcb_task_"..curTaskCfg.type..".png"
    print(bgstr)

    local backSprie=G_addSp(cell, ccp(G_SW/2,cellH/2), bgstr, {anchorCcp=ccp(0.5,0.5)})
    
    local taskStr = getlocal("ac_zlcb_task_"..curTaskCfg.type)
    if curTaskCfg.type == "sc" then
        taskStr = getlocal("ac_zlcb_task_"..curTaskCfg.type,{curTaskCfg.num,getlocal("serverCompetition_ship_color_"..curTaskCfg.quality)})
    end
    G_addWrapLb(backSprie, ccp(150, G_getH(backSprie)-10), taskStr, G_getLS(20,16), 450, {anchorCcp=ccp(0,1)})

    local rewards = FormatItem(curTaskCfg.taskr)
    for k,v in pairs(rewards) do
        G_addItem(cell,self.layerNum,ccp(250,50),70,v,{anchorCcp=ccp(0.5,0.5)})
    end

    local function goto2()
        G_goToDialog(curTaskCfg.type, self.layerNum, true)
    end

    local btnStr = getlocal("ac_zjzb_lb8")
    local btnPic = "newUI_btn1.png"
    local btnCallFun = goto2
    local btnEnable = true
    local taskBtn = G_addBtn(backSprie, self.layerNum, ccp(G_getW(backSprie)-20,50), btnStr, btnPic, btnPic, btnCallFun, {anchorCcp=ccp(1,0.5),enabled=btnEnable})
end

function acZlcbDialog:updateUI()
    local vo = acZlcbVoApi:getAcVo()
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil then
            if self:checkCanRefresh() == true then
                --在此刷新
                self.tv:reloadData()
                if self.redPoint ~= nil then
                    print("==================刷新红点")
                    self.redPoint:setVisible(acZlcbVoApi:canReward())
                end
            end
        end
    end
end

function acZlcbDialog:dispose()
    G_rp("public/acZlcb")
    G_rp("public/achhjj")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end