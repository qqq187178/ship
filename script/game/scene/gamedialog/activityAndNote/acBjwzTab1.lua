acBjwzTab1=commonDialog:new()

function acBjwzTab1:new()
    local nc={}
    setmetatable(nc, self)
    self.__index=self
    G_addFlickerPlist()

    return nc
end 

function acBjwzTab1:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self.itemIdx=1--播放抽奖动画用的索引
    self.playSpeed=1--越大越慢
    self.finalStop=13--在抽出的道具上停留的时间 越大越久
    self.animaCount=0--记录动画播放圈数
    self.totalCount=2--动画播放总圈数-1
    self.finalTick=20--最后一圈速度，越大越慢 非线性

    self.tickCount=self.playSpeed
    self.finalCount=self.finalStop
    self.picTagNum=300
    self.getPicTagNum=200
    self.playAnima=false

    self:initTableView()
    return self.bgLayer
end

function acBjwzTab1:initTableView()
    local vo=acBjwzVoApi:getAcVo()
    local canReward = math.floor((vo.task[1] - vo.task[2]*vo.acCfg.recharge) / vo.acCfg.recharge)
    if canReward ~= 0 then
        self.noticeSp=G_addSp(self.bgLayer, ccp(95,G_SH-110), "NumBg.png", {anchorCcp=ccp(0.5,0.5),scale=1})
    end

    --tv容器
    self.tvW=G_SW
    self.cellH=150
    self.tvLen=1
    local function callFun(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local function callFun2(isMoved)
        self.isMoved = isMoved
    end
    self.tv = G_addTv(self.bgLayer, ccp(0,0), nil, CCSizeMake(self.tvW, G_SH), callFun, callFun2, self.cellH, self.tvLen)
end

function acBjwzTab1:tvHandler(cell,idx,cellH)
    local vo=acBjwzVoApi:getAcVo()

    local bkgStr = "public/acBjwzTiny/ac_bjwz_bkg.jpg"
    -- local bkgY = G_is5x(0,0)
    -- local bkgAnchor = ccp(0.5, 0)
    local bkgY = -20
    local bkgAnchor = ccp(0.5, 0.58)
    -- if vo.version == 5 then
    --     bkgStr = "public/acBjwzTiny/ac_bjwz_v5_bkg.jpg"
    --     bkgY = G_SH-260
    --     bkgAnchor = ccp(0.5, 1)
    -- end

    --背景图片
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    local tab1BKG =CCSprite:create(bkgStr)
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tab1BKG:setAnchorPoint(bkgAnchor)
    tab1BKG:setPosition(G_SW/2, bkgY)
    tab1BKG:setScale(G_SW/tab1BKG:getContentSize().width)
    tab1BKG:setOpacity(255)
    cell:addChild(tab1BKG)


    -- info  活动Banner 时间和弹出信息

    local bannerStr = "public/acBjwzTiny/ac_bjwz_banner1.jpg"
    local bannerY = 0
    if vo.version == 5 then
        bannerStr = "public/acBjwzTiny/ac_bjwz_v5_banner1.png"
        bannerY = 65
    end

    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA8888)
    self.tab1Banner =CCSprite:create(bannerStr)
    local tab1Banner=self.tab1Banner
    CCTexture2D:setDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    CCTexture2D:setPvrDefaultAlphaPixelFormat(kCCTexture2DPixelFormat_RGBA4444)
    tab1Banner:setAnchorPoint(ccp(1,1))
    tab1Banner:setPosition(G_SW, bannerY)
    tab1Banner:setScale(G_SW/tab1Banner:getContentSize().width)
    tab1Banner:setOpacity(255)
    cell:addChild(tab1Banner)

    local timeLbY = G_getH(tab1Banner) - 5
    if vo.version == 5 then
        timeLbY = G_getH(tab1Banner) - 85
    end

    local timeLb =G_addAcTime(tab1Banner, vo.st, vo.acEt, ccp(G_getW(tab1Banner)/2, timeLbY), {anchorCcp=ccp(0.5,1), type=0, fsize=22, fColor=G_subTitleColor})
    timeLb:setColor(G_subTitleColor)
    
    if vo.appear == 2 then
        G_addInfoBtn(tab1Banner, self.layerNum, ccp(G_SW - 35, G_getH(tab1Banner)-20), 4, "ac_bjwz_v2_info",{touchNum=5, scale=1,paramTb={{},{},{},{vo.acCfg.showPerRate*100},{}}})
    else
        local reward2=FormatItem(vo.acCfg.p8, true, true)[21].name
        G_addInfoBtn(tab1Banner, self.layerNum, ccp(G_SW - 35, G_getH(tab1Banner)-20), 5, "ac_bjwz_info",{touchNum=5, scale=1,paramTb={{reward2},{reward2},{reward2},{reward2},{vo.acCfg.showPerRate*100}}})
    end
    
    --奖励进度
    local rechargeNum = vo.acCfg.recharge --每充值多少钻获得一份奖励
    local totalNum = vo.task[2] --奖励领取次数
    local curNum = vo.task[1] - vo.task[2]*rechargeNum --当前任务进度
    if curNum > rechargeNum then
        curNum = rechargeNum
    end
    local canReward = math.floor((vo.task[1] - vo.task[2]*rechargeNum) / rechargeNum) --可获得多少次奖励
    local rd = FormatItem(vo.acCfg.rechargeGet)[1] --奖励物品
    G_addWrapLb(tab1Banner, ccp(150, 50), getlocal("ac_bjwz_lb1",{curNum,rechargeNum,vo.acCfg.rechargeGet.bjwz[1].p1}), G_getLS(20,16),350, {anchorCcp=ccp(0,0)})
    if canReward ~= 0 then
        G_addLb(tab1Banner, ccp(G_getW(tab1Banner) - 120, 65), getlocal("activity_fqdzz_get",{canReward}), G_getLS(20,16), {anchorCcp=ccp(0,0)})
        acBjwzVoApi:canReward(true)
    end
    G_addItem(tab1Banner, self.layerNum, ccp(10,10), 110, rd, {anchorCcp=ccp(0,0), touchNum=5, isShowNum=true})

    -- 进度条
    AddProgramTimer(tab1Banner, ccp(315,37), 101, 102, " ", "ac_bjwz_ProgramTimer0.png", "ac_bjwz_ProgramTimer1.png", 103, 1.15,nil,nil,nil, 5)
    local timerSprite = tolua.cast(tab1Banner:getChildByTag(101), "CCProgressTimer")
    local timerLabel = tolua.cast(timerSprite:getChildByTag(102), "CCLabelTTF")
    local timerSpriteBg = tolua.cast(tab1Banner:getChildByTag(103), "CCProgressTimer")
    timerSprite:setPercentage(curNum/rechargeNum * 100)

    -- 充值/领取奖励按钮
    if curNum == rechargeNum then
        local function getreward()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.bjwz then
                    acBjwzVoApi:updateData(sData.data.bjwz) 
                    FormatItem2(sData.data.bjwz.reward, true, true)
                    self.parent:update()
                end
            end
            socketHelper:bjwz_task(realSwitchSubTab)
        end
        G_addBtn(tab1Banner, self.layerNum, ccp(G_getW(tab1Banner) - 140, 10), getlocal("aiTroops_lb16"), "ac_common_btn17.png", "ac_common_btn18.png", getreward, {anchorCcp=ccp(0,0), touchNum=5})
    else
        local function gotoRecharge()
            local function realSwitchSubTab(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.bjwz then
                    acBjwzVoApi:updateData(sData.data.bjwz) 
                    self.parent:update()
                end
            end
            vipVoApi:showRechargeDialog(self.layerNum)
        end
        G_addBtn(tab1Banner, self.layerNum, ccp(G_getW(tab1Banner) - 140, 10), getlocal("ac_anniversary2_btn_gocharge"), "ac_common_btn17.png", "ac_common_btn18.png", gotoRecharge, {anchorCcp=ccp(0,0), touchNum=5}) 
    end
    
    --抽奖界面
    local itemW=G_is5x(85,65) --图标宽度
    local pool
    for k, v in pairs(vo.acCfg.poolList)do
        if v.rounds[1]<=vo.dn+1 and vo.dn+1<=v.rounds[2] then--设置奖池
            pool=v.pool
            break
        end
    end
    if pool~=nil then
        self.rdTb=FormatItem(vo.acCfg[pool], true, true)
    else
        self.rdTb=FormatItem(vo.acCfg[vo.acCfg.poolList[1].pool], true, true)
    end
    
    local rx = G_is5x(15,75)
    local ry = G_is5x(-100,-75)
    local function setItemIcon(posX,posY,itemLotteryIcon,itemGetIcon,itemLotteryIdx,rewardTable,itemScale,isF)--设置抽奖物品
        if itemLotteryIdx==21 then
            G_addSp(tab1Banner, ccp(posX+itemW,posY+itemW), itemLotteryIcon, {anchorCcp=ccp(0.5,0.5),opacity=0, tag=self.picTagNum+itemLotteryIdx,scale=2.7*itemScale})--动画素材
        else
            G_addSp(tab1Banner, ccp(posX+itemW/2,posY+itemW/2), itemLotteryIcon, {anchorCcp=ccp(0.5,0.5),opacity=0, tag=self.picTagNum+itemLotteryIdx,scale=2.7*itemScale})--动画素材
        end
        local itemBj = G_addItem(tab1Banner, self.layerNum, ccp(posX+ itemW*itemScale/2,posY+itemW*itemScale/2), itemW*itemScale, rewardTable, {anchorCcp=ccp(0.5,0.5), touchNum=5, isShowNum=true,numSize=22*itemScale})--物品
        local getPic
        local getPicPro
        if itemLotteryIdx==21 then
            getPic=G_addSp(tab1Banner, ccp(0,0), itemGetIcon, {anchorCcp=ccp(0.5,0.5),opacity=0,scale=itemScale})--已获得的物品
            getPicPro=G_addSp(tab1Banner, ccp(0,0), "BlackAlphaBg.png", {anchorCcp=ccp(0.5,0.5),opacity=0,scale=2*itemScale})--已获得的物品
            tab1BKG:setPositionY(itemBj:getPositionY() - 140)
        else
            getPic=G_addSp(tab1Banner, ccp(0,0), itemGetIcon, {anchorCcp=ccp(0.5,0.5),opacity=0})--已获得的物品
            getPicPro=G_addSp(tab1Banner, ccp(0,0), "BlackAlphaBg.png", {anchorCcp=ccp(0.5,0.5),opacity=0,scale=2*itemScale})--已获得的物品
        end
        
        if vo.p[itemLotteryIdx] == 1 then
            getPic:setOpacity(255)
            getPicPro:setOpacity(180)
        end
        if rewardTable.type=="p" then
            G_showPropDetail2(rewardTable.key,itemBj,nil,nil,self.layerNum,nil,0)--宝箱
        end
        if isF~=nil then
            
            G_addRectFlicker2(itemBj,1.4,1.4,isF,nil,ccp(55,55))

            --G_addRectFlicker2(parentBg,scaleX,scaleY,flickerIdx,picName,flickerPos,lnum)--picName flickerIdx: 黄色 y 1  蓝色 3   紫色 p 2
        end
    end

    local icon21Scale = 1.8
    if vo and vo.version == 5 then
        icon21Scale = 1.5
    end

    local posTable={
        {posX=rx+(itemW+20)*0, posY=ry-(itemW+20)*0,itemLotteryIndex=1,itemScale=1},
        {posX=rx+(itemW+20)*1, posY=ry-(itemW+20)*0,itemLotteryIndex=2,itemScale=1},
        {posX=rx+(itemW+20)*2, posY=ry-(itemW+20)*0,itemLotteryIndex=3,itemScale=1},
        {posX=rx+(itemW+20)*3, posY=ry-(itemW+20)*0,itemLotteryIndex=4,itemScale=1},
        {posX=rx+(itemW+20)*4, posY=ry-(itemW+20)*0,itemLotteryIndex=5,itemScale=1},
        {posX=rx+(itemW+20)*5, posY=ry-(itemW+20)*0,itemLotteryIndex=6,itemScale=1},
        {posX=rx+(itemW+20)*5, posY=ry-(itemW+20)*1,itemLotteryIndex=7,itemScale=1},
        {posX=rx+(itemW+20)*5, posY=ry-(itemW+20)*2,itemLotteryIndex=8,itemScale=1},
        {posX=rx+(itemW+20)*5, posY=ry-(itemW+20)*3,itemLotteryIndex=9,itemScale=1},
        {posX=rx+(itemW+20)*5, posY=ry-(itemW+20)*4,itemLotteryIndex=10,itemScale=1},
        {posX=rx+(itemW+20)*5, posY=ry-(itemW+20)*5,itemLotteryIndex=11,itemScale=1},
        {posX=rx+(itemW+20)*4, posY=ry-(itemW+20)*5,itemLotteryIndex=12,itemScale=1},
        {posX=rx+(itemW+20)*3, posY=ry-(itemW+20)*5,itemLotteryIndex=13,itemScale=1},
        {posX=rx+(itemW+20)*2, posY=ry-(itemW+20)*5,itemLotteryIndex=14,itemScale=1},
        {posX=rx+(itemW+20)*1, posY=ry-(itemW+20)*5,itemLotteryIndex=15,itemScale=1},
        {posX=rx+(itemW+20)*0, posY=ry-(itemW+20)*5,itemLotteryIndex=16,itemScale=1},
        {posX=rx+(itemW+20)*0, posY=ry-(itemW+20)*4,itemLotteryIndex=17,itemScale=1},
        {posX=rx+(itemW+20)*0, posY=ry-(itemW+20)*3,itemLotteryIndex=18,itemScale=1},
        {posX=rx+(itemW+20)*0, posY=ry-(itemW+20)*2,itemLotteryIndex=19,itemScale=1},
        {posX=rx+(itemW+20)*0, posY=ry-(itemW+20)*1,itemLotteryIndex=20,itemScale=1},
        {posX=G_getW(tab1Banner)/2-icon21Scale*itemW/2, posY=ry-(itemW+20)*2.5-0.5*itemW,itemLotteryIndex=21,itemScale=icon21Scale},
    }
    
    for k,v in pairs(self.rdTb) do
        local isF
        if v.isflash~=nil then
            isF=v.isflash
        end
        setItemIcon(posTable[k].posX,posTable[k].posY,"acFqdzz_checkUn.png","ac_common_gou.png",posTable[k].itemLotteryIndex,v,posTable[k].itemScale,isF)
    end


    if vo.p[21] == 0 then
        G_addWrapLb(tab1Banner, ccp(G_getW(tab1Banner)/2, -120), getlocal("ac_bjwz_lb4",{(21-vo.d),self.rdTb[21].name}), G_getLS(20,16),300, {anchorCcp=ccp(0.5,1),fColor=G_ColorYellow})
    else
        G_addWrapLb(tab1Banner, ccp(G_getW(tab1Banner)/2, -120), getlocal("ac_bjwz_lb12",{self.rdTb[21].name}), G_getLS(20,16),300, {anchorCcp=ccp(0.5,1),fColor=G_ColorYellow})
    end
    

    --抽奖消耗
    local lotteryCost = vo.acCfg.drawPropNums[vo.d+1] --本轮抽奖所需道具数量
    local lotteryCostDia = (lotteryCost - vo.bjwz_p1) * vo.acCfg.cost --本轮抽奖所需钻石数量
    
    if lotteryCost ~= 0 then
        local costSpY = -670-50
        local costSpY1 = -570

        if vo.bjwz_p1 >= lotteryCost then
            G_addLb(tab1Banner, ccp(300, G_is5x(costSpY,costSpY1)), getlocal("ac_qgjz_lb15",{vo.bjwz_p1,lotteryCost}), G_getLS(25,20), {anchorCcp=ccp(0,0.5)})
            G_addSp(tab1Banner, ccp(260, G_is5x(costSpY,costSpY1)), "ac_bjwz_reward21.png", {anchorCcp=ccp(0,0.5), scale=0.33})
        elseif vo.bjwz_p1 < lotteryCost and vo.bjwz_p1 > 0 then
            G_addLb(tab1Banner, ccp(210, G_is5x(costSpY,costSpY1)), getlocal("ac_qgjz_lb15",{vo.bjwz_p1,lotteryCost}), G_getLS(25,20), {anchorCcp=ccp(0,0.5)})
            G_addSp(tab1Banner, ccp(170, G_is5x(costSpY,costSpY1)), "ac_bjwz_reward21.png", {anchorCcp=ccp(0,0.5), scale=0.33})
            G_addLb(tab1Banner, ccp(390, G_is5x(costSpY,costSpY1)), getlocal("alliance_email_content93",{lotteryCostDia}), G_getLS(25,20), {anchorCcp=ccp(0,0.5)})
            G_addSp(tab1Banner, ccp(355, G_is5x(costSpY,costSpY1)), "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
        elseif vo.bjwz_p1 == 0 then
            G_addLb(tab1Banner, ccp(300, G_is5x(costSpY,costSpY1)), getlocal("alliance_email_content93",{lotteryCostDia}), G_getLS(25,20), {anchorCcp=ccp(0,0.5)})
            G_addSp(tab1Banner, ccp(265, G_is5x(costSpY,costSpY1)), "IconGold.png", {anchorCcp=ccp(0,0.5), scale=1})
        end
    end

    --收集、重置按钮
    local function lotterySure()
        if playerVoApi:getGems()<lotteryCostDia then
            GemsNotEnoughDialog(nil,nil,lotteryCostDia-playerVoApi:getGems(),self.layerNum+2,lotteryCostDia)
            return
        end
        if lotteryCostDia>0 then
            playerVoApi:setGems(playerVoApi:getGems()-lotteryCostDia)
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.bjwz then
                acBjwzVoApi:updateData(sData.data.bjwz) 
                self.parent:update()
                self.rewardIdx=sData.data.bjwz.idx
                self.playAnima=true
                self.rewardItem=sData.data.bjwz.reward
                self.hRewardItem=sData.data.bjwz.hReward
                if self.lotterBtn~=nil then
                    self.lotterBtn:setEnabled(false)
                end
                
                if self.resetBtn~=nil then
                    self.resetBtn:setEnabled(false)
                end
            end
        end
        socketHelper:bjwz_lottery(realSwitchSubTab)
    end

    local function lotteryBTN()
        local smallD=smallDialog:new()
        if lotteryCostDia<1 then
            lotterySure()
        else
            if base.harmonyversion == 1 then
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),lotterySure,getlocal("dialog_title_prompt"),getlocal("sh_ac_bjwz_lb7",{tonumber(lotteryCostDia)}),nil,self.layerNum+1)
            else
                smallD:initSureAndCancle("PanelHeaderPopup.png",CCSizeMake(550,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),lotterySure,getlocal("dialog_title_prompt"),getlocal("ac_bjwz_lb7",{tonumber(lotteryCostDia)}),nil,self.layerNum+1)
            end
        end
    end
    
    local function resetLotteryBTN()
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data.bjwz then
                acBjwzVoApi:updateData(sData.data.bjwz) 
                self.parent:update()
            end
        end
        socketHelper:bjwz_reset(realSwitchSubTab)
    end

    local function nilFunc()
    end

    local function showSmallDialog()
        smallDialog:showSureAndCancle("PanelHeaderPopup.png",CCSizeMake(500,400),CCRect(0, 0, 400, 350),CCRect(168, 86, 10, 10),resetLotteryBTN,getlocal("dialog_title_prompt"),getlocal("ac_bjwz_lb3"),nil,self.layerNum+1,nil,nil,nilFunc,getlocal("confirm"),getlocal("cancel"))
    end

    local sh_rx
    local sh_ry
    if base.harmonyversion == 1 then
        G_addLb(tab1Banner, ccp(G_getW(tab1Banner)/2, G_is5x(-830,-545)), getlocal("sh_ac_bjwz_lb1",{"微量小资源箱"}), G_getLS(20,16), {anchorCcp=ccp(0.5,0),fColor=G_ColorYellow})
        sh_rx=G_getW(tab1Banner)/2
        sh_ry=G_is5x(-800,-650)
    else
        sh_rx=G_getW(tab1Banner)/2
        sh_ry=G_is5x(-800,-650)
    end

    if vo.p[21] == 0 then--未抽中大奖
        if lotteryCost == 0 then
            self.lotterBtn=G_addBtn(tab1Banner, self.layerNum, ccp(sh_rx,sh_ry), getlocal("daily_lotto_tip_2"), "ac_common_btn3.png", "ac_common_btn4.png", lotteryBTN, {anchorCcp=ccp(0.5,0), touchNum=5}) 
            self.resetBtn=G_addBtn(tab1Banner, self.layerNum, ccp(G_getW(tab1Banner)/2, G_is5x(-490,-420)), getlocal("dailyTaskReset"), "ac_common_btn3.png", "ac_common_btn4.png", showSmallDialog, {anchorCcp=ccp(0.5,0), touchNum=5}) 
            self.resetBtn:setEnabled(false)
            self.resetBtn:setVisible(false)
        else
            self.lotterBtn=G_addBtn(tab1Banner, self.layerNum, ccp(sh_rx,sh_ry), getlocal("activity_republicHui_commonBtn"), "ac_common_btn3.png", "ac_common_btn4.png", lotteryBTN, {anchorCcp=ccp(0.5,0), touchNum=5}) 
            self.resetBtn=G_addBtn(tab1Banner, self.layerNum, ccp(G_getW(tab1Banner)/2, G_is5x(-490,-420)), getlocal("dailyTaskReset"), "ac_common_btn3.png", "ac_common_btn4.png", showSmallDialog, {anchorCcp=ccp(0.5,0), touchNum=5}) 
            self.resetBtn:setEnabled(false)
            self.resetBtn:setVisible(false)
        end
        
    elseif vo.p[21] == 1 then
        self.lotterBtn=G_addBtn(tab1Banner, self.layerNum, ccp(sh_rx,sh_ry), getlocal("activity_republicHui_commonBtn"), "ac_common_btn3.png", "ac_common_btn4.png", lotteryBTN, {anchorCcp=ccp(0.5,0), touchNum=5}) 
        self.resetBtn=G_addBtn(tab1Banner, self.layerNum, ccp(G_getW(tab1Banner)/2, G_is5x(-490,-420)), getlocal("dailyTaskReset"), "ac_common_btn3.png", "ac_common_btn4.png", showSmallDialog, {anchorCcp=ccp(0.5,0), touchNum=5}) 
    end


end

--[[self.itemIdx=1--播放抽奖动画用的索引
    self.playSpeed=80--越大越慢
    self.animaCount=0--记录动画播放圈数
    self.rewardIdx--奖励的idx
    self.tickCount=self.playSpeed]]

--循环减tickCount，当playspeed=0时
function acBjwzTab1:fastTick()

    if self and self.playAnima==true then
        local animaPic=tolua.cast(self.tab1Banner:getChildByTag(self.picTagNum+self.itemIdx),"CCSprite")
        local nextAnimaPic
        animaPic:setOpacity(255)
        if self.itemIdx>20 then
            nextAnimaPic=tolua.cast(self.tab1Banner:getChildByTag(self.picTagNum+1),"CCSprite")
        else
            nextAnimaPic=tolua.cast(self.tab1Banner:getChildByTag(self.picTagNum+1+self.itemIdx),"CCSprite")
        end
        if self.animaCount<self.totalCount then
            self.tickCount=self.tickCount-1
            if self.tickCount==0 then
                self.tickCount=self.playSpeed
                --在此播放动画
                animaPic:setOpacity(0)
                nextAnimaPic:setOpacity(255)
                --在此播放动画
                self.itemIdx=self.itemIdx+1
                if self.itemIdx>21 then
                    self.itemIdx=1
                    self.animaCount=self.animaCount+1
                end
            end
        else
            if self.itemIdx==self.rewardIdx then
                self.finalCount=self.finalCount-1
                if self.finalCount==0 then
                    self.playAnima=false
                    local stopAnimaPic=tolua.cast(self.tab1Banner:getChildByTag(self.picTagNum+self.itemIdx),"CCSprite")
                    stopAnimaPic:setOpacity(0)
                    self.itemIdx=1
                    self.animaCount=0
                    self.tickCount=self.playSpeed
                    self.finalCount=self.finalStop
                    FormatItem2(self.rewardItem, true, true)
                    if base.harmonyversion == 1 then
                        FormatItem2(self.hRewardItem, true, false)
                    end
                    self.lotterBtn:setEnabled(true)
                    if self.resetBtn~=nil then
                        self.resetBtn:setEnabled(true)
                        self.resetBtn:setVisible(true)
                    end
                    self.parent:update()
                end
            else
                self.tickCount=self.tickCount-1
                if self.tickCount==0 then
                    self.tickCount=math.ceil(self.finalTick/self.rewardIdx)
                    --在此播放动画
                    animaPic:setOpacity(0)
                    nextAnimaPic:setOpacity(255)
                    --在此播放动画
                    self.itemIdx=self.itemIdx+1
                end
            end
        end
    end
end

function acBjwzTab1:updateUI()
    local vo = acBjwzVoApi:getAcVo()
    
    if vo ~= nil then
        if activityVoApi:isStart(vo) == false then -- 活动突然结束了并且当前板子还打开着，就要关闭板子
            if self ~= nil then
                self:close()
            end
        elseif self ~= nil and self.tv ~= nil then -- 如果数据发生了改变并且当前板子还打开着，就要刷新板子
          --在此刷新
          if acBjwzTab1:checkCanRefresh() == true then
            local recordPoint=self.tv:getRecordPoint()
            self.tv:reloadData()
            self.tv:recoverToRecordPoint(recordPoint)
            local canReward = math.floor((vo.task[1] - vo.task[2]*vo.acCfg.recharge) / vo.acCfg.recharge)
            if self.noticeSp~=nil then
                if canReward ~= 0 then
                    self.noticeSp:setOpacity(255)
                else
                    self.noticeSp:setOpacity(0)
                end
            end
          end
        end
    end
end

function acBjwzTab1:dispose()
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
    self = nil

    local vo=acBjwzVoApi:getAcVo()
    local bannerStr = "public/acBjwzTiny/ac_bjwz_banner1.jpg"
    local bkgStr = "public/acBjwzTiny/ac_bjwz_bkg.jpg"
    if vo.version == 5 then
        bannerStr = "public/acBjwzTiny/ac_bjwz_v5_banner1.png"
        bkgStr = "public/acBjwzTiny/ac_bjwz_v5_bkg.jpg"
    end

    spriteController:removeTexture(bkgStr)
    spriteController:removeTexture(bannerStr)
    G_removeFlickerPlist()
end
