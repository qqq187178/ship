
acMrthlbTab2=commonDialog:new()

function acMrthlbTab2:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    return nc
end 

function acMrthlbTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum=layerNum
    self.parent=parent

    self:initTableView()
    return self.bgLayer
end

function acMrthlbTab2:getShowTb()
    local vo=acMrthlbVoApi:getAcVo()
    self.cdLb={}
    self.temp={}
    self.canGetTb={}
    self.preTb={}

    for k, v in pairs(vo.acCfg.mainRewardList) do
        if vo.openServerTime + v.openTime*24*60*60 <= base.serverTime then
            table.insert(self.temp,k)
        else
            if v.preview == 1 and (vo.openServerTime + (v.openTime-v.preTime)*24*60*60 <= base.serverTime) then
                table.insert(self.preTb,k)
            end
        end
    end
    self.canGetNum=#self.temp
    for k, v in pairs(self.temp) do
        table.insert(self.canGetTb,self.temp[#self.temp-k+1])
    end
    if #self.preTb > 0 then
        for k, v in pairs(self.preTb) do
            table.insert(self.canGetTb,v)
        end
    end
    
end

function acMrthlbTab2:initTableView()
    local vo=acMrthlbVoApi:getAcVo()
    self.refreshCount = 0

    local function clickTabBtn()
        self.parent:tabClick(0)
    end
    local tabBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(35,G_getH(self.bgLayer)-230), nil, "ac_mrthlb_tabBtn.png", "ac_mrthlb_tabBtnDown.png", clickTabBtn,{touchNum=10})
    --G_addLb(tabBtn, ccp(G_getW(tabBtn)/2,G_getH(tabBtn)+2), getlocal("ac_mrthlb_btnDesc2"), G_getLS(20,14), {anchorCcp=ccp(0.5,0),fColor=ccc3(0,0,0)})
    G_addWrapLb(tabBtn, ccp(G_getW(tabBtn)-5,G_getH(tabBtn)/2+2), getlocal("ac_mrthlb_btnDesc2"), G_getLS(18,14), 100,{anchorCcp=ccp(1,0.5),fColor=ccc3(0,0,0),lbType="center"})
    G_addSp(tabBtn, ccp(10,G_getH(tabBtn)/2), "ac_mrthlb_tabBtnE.png", {anchorCcp=ccp(0,0.5),scale=1})

    self:getShowTb()
    

    --tv容器
    self.tvW=G_SW
    self.cellH=270
    self.tvLen=math.ceil(#self.canGetTb/3)
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,10), self.layerNum, CCSizeMake(self.tvW, G_getH(self.bgLayer)-290), callFun, callFun2, self.cellH, self.tvLen)
end

function acMrthlbTab2:tvHandler(cell,idx,cellH)
    local vo=acMrthlbVoApi:getAcVo()

    for i = 1, 3, 1 do
        local showState = 1 -- 可选择 1 预告中 2
        if (idx*3+i) <= #self.canGetTb then
            if (idx*3+i) > self.canGetNum then
                showState = 2
            end
            local cIdx = string.find(vo.acCfg.mainRewardList[self.canGetTb[idx*3+i]].hero,"_") + 1
            local cellBkg = G_addSp(cell, ccp(10+(i-1)*215,cellH/2), "ac_mrthlb_tab2Bkg.png", {anchorCcp=ccp(0,0.5)})
            G_addLb(cellBkg, ccp(G_getW(cellBkg)/2,G_getH(cellBkg)-5), heroVoApi:getHeroName(string.sub(vo.acCfg.mainRewardList[self.canGetTb[idx*3+i]].hero,cIdx)), G_getLS(20,16), {anchorCcp=ccp(0.5,1),fColor=G_PropertyColor23})
            local heroBkg = G_addSp(cellBkg, ccp(G_getW(cellBkg)/2,G_getH(cellBkg)/2+10), "ac_mrthlb_chooseHeroBg.png", {anchorCcp=ccp(0.5,0.5)})
            
            local spAdd=heroVoApi:getHeroIcon(string.sub(vo.acCfg.mainRewardList[self.canGetTb[idx*3+i]].hero,cIdx))
            spAdd:setAnchorPoint(ccp(0.5,0.5))
            spAdd:setPosition(ccp(G_getW(heroBkg)/2,G_getH(heroBkg)/2))
            heroBkg:addChild(spAdd)

            local function showHDialog()
                local heroVo = heroVoApi:getHeroVoForBest(string.sub(vo.acCfg.mainRewardList[self.canGetTb[idx*3+i]].hero,cIdx))
                heroVoApi:showHeroDetailsDialog(self.layerNum + 1, nil, heroVo, true)
            end
            local forbidSp=LuaCCScale9Sprite:createWithSpriteFrameName("BlackBg.png",CCRect(2,2,2,2),showHDialog)
            forbidSp:setTouchPriority(-(self.layerNum-1)*20-5)
            forbidSp:setAnchorPoint(ccp(0.5,0.5))
            forbidSp:setContentSize(CCSize(120,120))
            forbidSp:setPosition(G_getW(spAdd)/2,G_getH(spAdd)/2)
            spAdd:addChild(forbidSp,9)
            forbidSp:setVisible(false)


            if showState == 1 then
                local function btnFun()
                    local function sureFun()
                        local function realSwitchSubTab(fn,data)
                            local ret,sData=base:checkServerData(data)
                            if ret==true and sData.data.mrthlb then
                                acMrthlbVoApi:refresh(sData)
                                self.parent:update()
                                self.parent:tabClick(0)
                            end
                        end
                        socketHelper:mrthlb_select(self.canGetTb[idx*3+i],realSwitchSubTab)
                    end
                    smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),sureFun,getlocal("dialog_title_prompt"),getlocal("ac_mrthlb_lb5"),nil,self.layerNum+1)
                end
                local btnEnable = true
                local btnLb = getlocal("dailyAnswer_tab1_btn")
                if vo.selectIndex == self.canGetTb[idx*3+i] then
                    btnEnable = false
                    btnLb = getlocal("choosed")
                end
                G_addBtn(cellBkg, self.layerNum, ccp(G_getW(cellBkg)/2,5), btnLb, "ac_mrthlb_tab2Btn.png", "ac_mrthlb_tab2Btn.png", btnFun, {anchorCcp=ccp(0.5,0),scale=0.8,fsize=G_getLS(22/0.8,16/0.8),enabled=btnEnable})
            else
                G_addLb(cellBkg, ccp(G_getW(cellBkg)/2,35), getlocal("ac_mrthlb_lb3"), G_getLS(20,16), {anchorCcp=ccp(0.5,0)})
                self.cdLb[self.canGetTb[idx*3+i]] = G_addLb(cellBkg, ccp(G_getW(cellBkg)/2,10), G_getCountdownTimeStr(vo.openServerTime + vo.acCfg.mainRewardList[self.canGetTb[idx*3+i]].openTime*24*60*60-base.serverTime), G_getLS(20,16), {anchorCcp=ccp(0.5,0),fColor=G_PropertyColor18})
            end
        end
    end
end

function acMrthlbTab2:tick()
    local vo=acMrthlbVoApi:getAcVo()
    for k, v in pairs(self.cdLb) do
        v:setString(G_getCountdownTimeStr(vo.openServerTime + vo.acCfg.mainRewardList[k].openTime*24*60*60-base.serverTime))
        if vo.openServerTime + vo.acCfg.mainRewardList[k].openTime*24*60*60-base.serverTime <= 0 then
            if self.refreshCount < 5 then
                self.refreshCount = self.refreshCount + 1
                self:updateUI()
            end
        end
    end

end

function acMrthlbTab2:updateUI()
    local vo = acMrthlbVoApi:getAcVo()
    if vo ~= nil then
        if self ~= nil and self.tv ~= nil then
            self:getShowTb()
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
        end
    end
end

function acMrthlbTab2:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self=nil
end
