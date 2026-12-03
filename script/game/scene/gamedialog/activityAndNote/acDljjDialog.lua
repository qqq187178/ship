acDljjDialog = {}

function acDljjDialog:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.bgLayer = nil
    self.layerNum = nil

    G_ap("public/acDljj/acDljj",1,true)
    return nc
end 

function acDljjDialog:showDialog(layerNum)
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true then
            local acVo = dailyActivityVoApi:getActivityVo("dljj")
            acVo:updateSpecialData(sData.data.dybjj)

            local td = acDljjDialog:new()
            local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_dljj_title"),true,layerNum + 1)
            sceneGame:addChild(dialog,layerNum)
        end
    end
    socketHelper:dljj_refresh(ttcallFun)
    -- local td = acDljjDialog:new()
    -- local dialog = td:init("panelBg.png",true,CCSizeMake(768,800),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),{},nil,nil,getlocal("activity_dljj_title"),true,layerNum + 1)
    -- sceneGame:addChild(dialog,layerNum)
end

function acDljjDialog:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.bgLayer:setContentSize(CCSizeMake(G_SW,G_SH-80-140))
    self.layerNum=layerNum
    self.parent=parent

    self:refreshData()
    
    self.initFlag = true
    return self.bgLayer
end

function acDljjDialog:refreshData()
    local function ttcallFun(fn,data)
        local ret,sData=base:checkServerData(data)
        if ret==true and sData.data.dljj then
            local acVo = acFFAcVoApi:getActivityVo("dljj")
            acVo:updateSpecialData(sData.data.dljj)
            self:initTableView()
        end
    end
    socketHelper:dljj_refresh(ttcallFun)
    -- self:initTableView()
end

function acDljjDialog:initTableView()
    local vo = acDljjVoApi:getAcVo()
    local cfg = dljjCfg
    self.banner = G_addSp_noPlist(self.bgLayer,"public/acDljj/ac_dljj_banner.jpg",ccp(G_SW/2,G_SH-240),{anchorCcp=ccp(0.5,1)})
    -- self.banner:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    local maskSp1 = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,G_SH-160), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 250), {anchorCcp=ccp(0.5, 1), childNum = 2})
    maskSp1:setOpacity(1)
    maskSp1:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
    local maskSp2 = G_addScale9Sp(self.bgLayer, ccp(G_SW/2,0), "BlackAlphaBg.png", CCRect(10, 10, 1, 1), CCSizeMake(G_SW, 200), {anchorCcp=ccp(0.5, 0), childNum = 2})
    maskSp2:setOpacity(1)
    maskSp2:setTouchPriority(-(self.layerNum - 1) * 20 - 7)

    G_addWrapLb(self.bgLayer,ccp(80,G_SH-260),getlocal("ac_dljj_mainInfo"),G_getLS(24,18),200,{anchorCcp=ccp(0,1),isBold=true})
    G_addWrapLb(self.bgLayer,ccp(80,G_SH-330),getlocal("ac_dljj_mainInfo2"),G_getLS(24,18),200,{anchorCcp=ccp(0,1),isBold=true})

    self.curTab = 1

    local blStr = ""..cfg.indexList[self.curTab].showNumCN
    if G_isGermony() then
        blStr = ""..cfg.indexList[self.curTab].showNumDE
    end
    self.numPicParent1 = CCNode:create()
    self.bgLayer:addChild(self.numPicParent1,3)
    local initX = 30
    for i=1,#blStr do
        G_addSp(self.numPicParent1,ccp(initX,G_SH-340),"ac_dljj_num_"..string.sub(blStr,i,i)..".png",{anchorCcp=ccp(0.5,0.5)})
        initX = initX+30
    end

    local infoBtn,infoMenu = G_addInfoBtn(self.bgLayer, self.layerNum, ccp(G_SW-35, G_SH-280), 4, "ac_dljj_info")
    infoBtn:setScale(0.8)
    infoMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8)

    local firstPosX = 80

    self.tabBtnList = {}
    self.rpList = {}

    self.jjList = cfg.indexList
    if vo and vo.buyed then
        self:sortJjList()
    end

    local cb1 = function(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return #self.jjList
        elseif fn=="tableCellSizeForIndex" then
            local tmpSize=CCSizeMake(195,60)
            return tmpSize
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()
            local callBack = function()
                self:changeTab(self.jjList[idx+1].index)
            end
            local tabBtn = CCMenu:create()
            local tabBtnItem
            tabBtnItem = CCMenuItemImage:create("ac_dljj_tbBtn.png", "ac_dljj_tbBtn.png","ac_dljj_tbBtn_on.png")
            tabBtnItem:setPosition(0,0)
            tabBtnItem:setScaleX(0.6)
            tabBtn:addChild(tabBtnItem)
            tabBtnItem:setAnchorPoint(CCPointMake(0,0))
            tabBtnItem:registerScriptTapHandler(callBack)
            local btnstr = "ac_dljj_"..self.jjList[idx+1].name
            local btnlb = G_addWrapLb(tabBtnItem, ccp(tabBtnItem:getContentSize().width /2, tabBtnItem:getContentSize().height /2), getlocal(btnstr), G_getLS(22, 18), 175, {anchorCcp=ccp(0.5, 0.5), lbType="center"})
            btnlb:setScaleX(1/0.6)
            tabBtn:setPosition(cell:getContentSize().width/2, cell:getContentSize().height/2)
            tabBtn:setTouchPriority(-(self.layerNum - 1) * 20 - 5)
            tabBtn:setBSwallowsTouches(true)
            self.tabBtnList[idx+1] = tabBtnItem
            if self.curTab == idx+1 then
                tabBtnItem:setEnabled(false)
            else
                tabBtnItem:setEnabled(true)
            end
            cell:addChild(tabBtn)

            local redPoint = G_addSp(tabBtnItem,ccp(300,45),"newNumBg.png",{anchorCcp=ccp(0.5,0.5)})
            redPoint:setVisible(vo and vo.buyed and vo.buyed[self.jjList[idx+1].index]==1 and vo.todayGot and vo.todayGot[self.jjList[idx+1].index] == 0)
            self.rpList[idx+1] = redPoint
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
    self.btnList = LuaCCTableView:createHorizontalWithEventHandler(hd1,CCSizeMake(600,60),nil)
    self.btnList:setPosition(20,G_SH-460)
    self.btnList:setAnchorPoint(ccp(0,0))
    self.btnList:setTableViewTouchPriority(-(self.layerNum-1)*20-8)
    self.bgLayer:addChild(self.btnList)

    self.curTab = 1
    self.rewardList = cfg["rewardList"..1]

    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end

    self.rewardTv = G_addTv(self.bgLayer,ccp(20,200),self.layerNum,CCSizeMake(600,G_SH-670),callFun,callFun2,130,#self.rewardList/5,{anchorCcp=ccp(0,0)})
    self.rewardTv:setTableViewTouchPriority(-(self.layerNum-1)*20-6)

    self.rewardTvRp = self.rewardTv:getRecordPoint()

    self.bottomBanner = G_addSp_noPlist(self.bgLayer,"public/acDljj/ac_dljj_rewardList"..self.curTab..".jpg",ccp(G_SW/2,100),{anchorCcp=ccp(0.5,0.5)})
    local bottomStr = getlocal("ac_dljj_gmjj"..self.curTab)
    if playerVoApi:getPlayerLevel() < cfg.indexList[self.curTab].levelLimit2 then
        bottomStr = getlocal("ac_dljj_djbz",{self.curTab})
    end
    G_addWrapLb(self.bgLayer,ccp(200,130),getlocal("ac_dljj_jz"),G_getLS(20,16),60,{anchorCcp=ccp(0,0.5)})
    local GemPic = G_addSp(self.bgLayer,ccp(280,130),"IconGold.png",{anchorCcp=ccp(0.5,0.5)})
    self.numPicParent = CCNode:create()
    self.bgLayer:addChild(self.numPicParent,3)
    local gemStr = ""..cfg.indexList[self.curTab].showGemCN
    local initX = 320
    for i=1,#gemStr do
        G_addSp(self.numPicParent,ccp(initX,130),"ac_dljj_num_"..string.sub(gemStr,i,i)..".png",{anchorCcp=ccp(0.5,0.5)})
        initX = initX+30
    end
    
    self.bottomLb = G_addWrapLb(self.bgLayer,ccp(200,110),bottomStr,G_getLS(20,16),230,{anchorCcp=ccp(0,1)})

    local buyCb = function()
        if playerVoApi:getPlayerLevel() < cfg.indexList[self.curTab].levelLimit2 then
            smallDialog:showTipsDialog("PanelPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),getlocal("ac_dljj_djbzTip"),28)
        else
            print("==================购买基金"..self.curTab)
            local six=cfg.indexList[self.curTab].chargeSectionCN
            if G_isGermony() == true then
                six=cfg.indexList[self.curTab].chargeSectionDE
            end
            local parStr=(zgmatchCfg.dljj+six-1).."_"..cfg.indexList[self.curTab].index
            if G_curPlatName()=="0" then
                ------- 直购测试接口 --------
                local function callBack()
                    G_closeAllCommonDialog()
                end
                socketHelper:dljj_testCharge(self.curTab,parStr,callBack)
                ----- 直购测试接口 --------
            else
                G_gotoPay(six,parStr,self.layerNum)
                G_closeAllCommonDialog()
            end
        end
    end
    local vipPoint = cfg.indexList[self.curTab].vipPointCN
    if G_isGermony() == true then
        vipPoint = cfg.indexList[self.curTab].vipPointDE
    end

    self.vipPic = G_addSp(self.bgLayer, ccp(G_SW-140,130), "vipPoint.png",{anchorCcp=ccp(0.5,0.5),scale=0.5})
    self.vipNum = G_addLb(self.bgLayer, ccp(G_SW-100,130),""..vipPoint,18,{anchorCcp=ccp(0.5,0.5)})
    local index = cfg.indexList[self.curTab].chargeSectionCN
    if G_isGermony() then
        index = cfg.indexList[self.curTab].chargeSectionDE
    end
    local moneyNum,mType = G_getMoneyName(index)
    local buyStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
    self.buyBtn,self.buyMenu,self.buyLb = G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-120,80),buyStr,"newUI_btn2.png","newUI_btn2.png",buyCb,{anchorCcp=ccp(0.5,0.5)})
    self.buyMenu:setTouchPriority(-(self.layerNum - 1) * 20 - 8)
    if vo and vo.buyed and vo.buyed[self.curTab] == 1 then
        self.buyBtn:setEnabled(false)
        self.buyLb:setString(getlocal("ac_dljj_yjs"))
        self.vipPic:setVisible(false)
        self.vipNum:setVisible(false)
    else
        self.buyBtn:setEnabled(true)
        self.buyLb:setString(buyStr)
        self.vipPic:setVisible(true)
        self.vipNum:setVisible(true)
    end
    self:changeTab(self.jjList[1].index)
end

function acDljjDialog:tick()
    
end

function acDljjDialog:tvHandler(cell,idx,cellH)
    local vo = acDljjVoApi:getAcVo()
    local cfg = dljjCfg

    for i=1,5,1 do
        local day = idx*5+i
        if day <= #self.rewardList then
            G_addSp(cell,ccp(120*i-60,65),"ac_dljj_rewardBg.png",{anchorCcp=ccp(0.5,0.5)})
            local tianLb = G_addLb(cell,ccp(120*i-45,110),getlocal("activity_monthlysign_pay_day"),G_getLS2(20,16),{anchorCcp=ccp(0.5,0.5),childNum=3})
            local dayStr = ""
            if day < 10 then
                dayStr = "0"
            end
            local dayNumLb = G_addLb(cell,ccp(120*i-90,110),dayStr..day,30,{anchorCcp=ccp(0.5,0.5),childNum=3})
            tianLb:setColor(G_ColorGray2)
            dayNumLb:setColor(G_ColorGray2)
            local item = G_getItemIcon(FormatItem(self.rewardList[day].r)[1],80,true,self.layerNum,nil,nil,nil,nil,nil,true)
            item:setPosition(120*i-60,50)
            item:setAnchorPoint(ccp(0.5,0.5))
            item:setTouchPriority(-(self.layerNum-1)*20-4)
            cell:addChild(item,3)

            if vo and vo.buyed and vo.buyed[self.curTab] == 1 and vo.todayGot and vo.todayGot[self.curTab] == 0 and vo.gotTimes and day == vo.gotTimes[self.curTab]+1 then--可领取
            -- if day == 4 then
                -- item:setTouchPriority(0)
                local lqCallBack = function()
                    print("领取奖励")
                    local callfun = function(fn,data)
                        local ret,sData=base:checkServerData(data)
                        if ret==true and sData.data.dljj then
                            local acVo = acFFAcVoApi:getActivityVo("dljj")
                            acVo:updateSpecialData(sData.data.dljj)
                            self:sortJjList2()
                            self.btnList:reloadData()
                            self.rewardTv:reloadData()
                            acFFAcVoApi:updateShowState(acVo)
                            self.parent:checkredPoint()
                        end
                        if ret == true and sData.data.reward then
                            FormatItem2(sData.data.reward,true,true)
                        end
                    end
                    socketHelper:dljj_reward(self.curTab,callfun)
                end
                local zhezhao = LuaCCSprite:createWithSpriteFrameName("ac_dljj_canGet.png",lqCallBack)
                zhezhao:setPosition(120*i-60,65)
                zhezhao:setAnchorPoint(ccp(0.5,0.5))
                zhezhao:setTouchPriority(-(self.layerNum-1)*20-5)
                zhezhao:setOpacity(150)
                cell:addChild(zhezhao,2)
                local klqEff = G_addSp(cell,ccp(120*i-60,65),"ac_dljj_klq_0.png",{anchorCcp=ccp(0.5,0.5),childNum=5})
                local klqAnim = G_getImageSequenceAnimate("ac_dljj_klq_",0,9,0.1,true)
                klqEff:runAction(klqAnim)
            else
                if vo and vo.gotTimes and (day <= vo.gotTimes[self.curTab] or (vo.todayGot and vo.todayGot[self.curTab] == 1 and day == vo.gotTimes[self.curTab])) then
                -- if day <=3 then
                    local flag = G_addSp(cell,ccp(120*i-60,60),"ac_dljj_hasGotFlag.png",{anchorCcp=ccp(0.5,0.5),childNum=5})
                    flag:setOpacity(220)
                end
            end
        end
    end
end

function acDljjDialog:changeTab(idx)
    local vo = acDljjVoApi:getAcVo()
    local cfg = dljjCfg
    print("切换界面:"..idx)
    self.rewardList = cfg["rewardList"..idx]
    self.curTab = idx
    -- self.btnList:reloadData()
    self.rewardTv:reloadData()

    --能显示几行
    local showLines = math.floor((G_SH-670)/130)

    self.overFlowLines = math.max(math.ceil((vo.gotTimes[self.curTab]-(5*showLines-1))/5),0)
    self.rewardTv:recoverToRecordPoint(CCPointMake(0,(G_SH-670-780)+130*self.overFlowLines))

    for i=1,#self.tabBtnList do
        if self.curTab == self.jjList[i].index then
            self.tabBtnList[i]:setEnabled(false)
        else
            self.tabBtnList[i]:setEnabled(true)
        end
    end

    local blStr = ""..cfg.indexList[self.curTab].showNumCN
    if G_isGermony() then
        blStr = ""..cfg.indexList[self.curTab].showNumDE
    end
    local initX = 30

    if self.numPicParent1 then
        self.numPicParent1:removeAllChildrenWithCleanup(true)
    end
    for i=1,#blStr do
        G_addSp(self.numPicParent1,ccp(initX,G_SH-340),"ac_dljj_num_"..string.sub(blStr,i,i)..".png",{anchorCcp=ccp(0.5,0.5)})
        initX = initX+30
    end

    local bottomStr = getlocal("ac_dljj_gmjj"..self.curTab)
    if playerVoApi:getPlayerLevel() < cfg.indexList[self.curTab].levelLimit2 then
        bottomStr = getlocal("ac_dljj_djbz",self.curTab)
    end
    self.bottomLb:setString(bottomStr)

    if self.numPicParent then
        self.numPicParent:removeAllChildrenWithCleanup(true)
    end
    local gemStr = ""..cfg.indexList[self.curTab].showGemCN
    local initX = 320
    for i=1,#gemStr do
        G_addSp(self.numPicParent,ccp(initX,130),"ac_dljj_num_"..string.sub(gemStr,i,i)..".png",{anchorCcp=ccp(0.5,0.5)})
        initX = initX+30
    end

    local index = cfg.indexList[self.curTab].chargeSectionCN
    if G_isGermony() then
        index = cfg.indexList[self.curTab].chargeSectionDE
    end
    local moneyNum,mType = G_getMoneyName(index)
    local buyStr = getlocal("ac_dybjj_lb1",{moneyNum,mType})
    if vo and vo.buyed and vo.buyed[self.curTab] == 1 then
        self.buyBtn:setEnabled(false)
        self.buyLb:setString(getlocal("ac_dljj_yjs"))
        self.vipPic:setVisible(false)
        self.vipNum:setVisible(false)
    else
        self.buyBtn:setEnabled(true)
        self.buyLb:setString(buyStr)
        self.vipPic:setVisible(true)
        self.vipNum:setVisible(true)
        local vipPoint = cfg.indexList[self.curTab].vipPointCN
        if G_isGermony() == true then
            vipPoint = cfg.indexList[self.curTab].vipPointDE
        end
        self.vipNum:setString(""..vipPoint)
    end
    self.bottomBanner:removeFromParentAndCleanup(true)
    self.bottomBanner = G_addSp_noPlist(self.bgLayer,"public/acDljj/ac_dljj_rewardList"..self.curTab..".jpg",ccp(G_SW/2,100),{anchorCcp=ccp(0.5,0.5)})
    self.bottomBanner:setTouchPriority(-(self.layerNum - 1) * 20 - 7)
end

function acDljjDialog:sortJjList()--初始排序
    local vo = acDljjVoApi:getAcVo()
    local cfg = dljjCfg

    local jjList = G_clone(cfg.indexList)

    local jjList2 = {}
    for k,v in pairs(jjList) do
        print(vo.buyed[v.index] == 1 and vo.gotTimes[v.index] == v.dayMax)
        if vo.buyed[v.index] == 1 and vo.gotTimes[v.index] == v.dayMax then
        else
            table.insert(jjList2,v)
        end
    end

    local sortFunc = function(a,b)
        if a and b then
            if vo.buyed[a.index] ~= vo.buyed[b.index] then
                return vo.buyed[a.index] > vo.buyed[b.index]
            else
                return a.index < b.index
            end
        end
    end
    table.sort(jjList2,sortFunc)

    self.jjList = jjList2
end

function acDljjDialog:sortJjList2()--领奖排序，不消失
    local vo = acDljjVoApi:getAcVo()
    local cfg = dljjCfg

    local jjList = G_clone(self.jjList)

    local jjList2 = {}
    for k,v in pairs(jjList) do
        table.insert(jjList2,v)
    end

    local sortFunc = function(a,b)
        if a and b then
            if vo.buyed[a.index] ~= vo.buyed[b.index] then
                return vo.buyed[a.index] > vo.buyed[b.index]
            else
                return a.index < b.index
            end
        end
    end
    table.sort(jjList2,sortFunc)

    self.jjList = jjList2
end

function acDljjDialog:dispose()
    self.bgLayer = nil
    self.layerNum = nil
    G_rp("public/acDljj/acDljj",2)
end