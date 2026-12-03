acSzrhTab2 = commonDialog:new()

function acSzrhTab2:new(rank)
    local nc={}
    setmetatable(nc, self)
    self.__index=self

    self.rankData = rank
    return nc
end 

function acSzrhTab2:init(layerNum,parent)
    self.bgLayer=CCLayer:create()
    self.layerNum=layerNum
    self.parent=parent
    self:initTableView()
    return self.bgLayer
end

function acSzrhTab2:initTableView()
    local vo = acSzrhVoApi:getAcVo()
    local cfg = acSzrhVoApi:getCfg()
    G_addSp_noPlist(self.bgLayer,"public/acSzrh/acSzrh_rankBanner.jpg",ccp(0,G_SH-80),{anchorCcp=ccp(0,1),childNum=0})

    local timeStr = activityVoApi:getActivityTimeStr(vo.et-86400, vo.et)
    G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-160),getlocal("recRewardTime"),20,{anchorCcp=ccp(0.5,1)})
    self.timeLb = G_addLb(self.bgLayer,ccp(G_SW/2,G_SH-180),timeStr,20,{anchorCcp=ccp(0.5,1)})

    G_addScale9Sp(self.bgLayer,ccp(5,G_SH-350),"BlackAlphaBg.png",CCRect(0,0,0,0),CCSizeMake(480,50),{anchorCcp=ccp(0,0),childNum=1})
    G_addWrapLb(self.bgLayer,ccp(5,G_SH-325),getlocal("ac_szrh_rankDesc",{cfg.timeNeed}),G_getLS(20,16),470,{anchorCcp=ccp(0,0.5),childNum=2})
    -- self.rankData = {
    --     {
    --         name="玩家名字七个字",
    --         score=1000,
    --         h1=1,
    --         h2=1,
    --         h3=1
    --     },
    --     {
    --         name="玩家名字七个字",
    --         score=999,
    --         h1=1,
    --         h2=1,
    --         h3=1
    --     },
    --     {
    --         name="玩家名字七个字",
    --         score=998,
    --         h1=1,
    --         h2=1,
    --         h3=1
    --     },
    --     {
    --         name="玩家名字七个字",
    --         score=997,
    --         h1=1,
    --         h2=1,
    --         h3=1
    --     },
    --     {
    --         name="玩家名字七个字",
    --         score=996,
    --         h1=1,
    --         h2=1,
    --         h3=1
    --     },
    -- }
    
    local callfun = function(cell,idx,cellH)
        self:tvHandler(cell,idx,cellH)
    end
    local callfun2 = function(isMoved)
        self.isMoved = isMoved
    end
    local len = 0
    if self.rankData then
        len = #self.rankData
    end
    G_addTv(self.bgLayer,ccp(0,130),self.layerNum,CCSizeMake(640,G_SH-500),callfun,callfun2,110,len,{anchorCcp=ccp(0,0)})

    if self.rankData == nil or #self.rankData == 0 then
        G_addLb(self.bgLayer,ccp(320,400),getlocal("serverWarLocal_noData"),G_getLS(20,16),{anchorCcp=ccp(0.5,0.5)})
    end

    local myRank = 0
    if self.rankData ~= nil then
        for k,v in pairs(self.rankData) do
            if v[3] == playerVoApi:getPlayerName() then
                myRank = k
                break
            end
        end
    end
    G_addScale9Sp(self.bgLayer,ccp(320,0),"ac_szrh_rankDi.png",CCRect(110,52,1,1), CCSizeMake(G_SW, 100),{anchorCcp=ccp(0.5,0),noTouch=true})
    self.scoreLb = G_addLb(self.bgLayer,ccp(30,70),getlocal("ac_yjxd_rank_myscore",{vo.score or 0}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})
    self.rankLb = G_addLb(self.bgLayer,ccp(30,30),getlocal("shanBattle_myRank",{myRank == 0 and getlocal("backstage30816") or myRank}),G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    local jlyl = function()
        require "luascript/script/game/scene/gamedialog/activityAndNote/acSzrhRankRewardDialog"
        local td = acSzrhRankRewardDialog:new()
        local initData = {layerNum = self.layerNum+1, parent=self, titleStr = getlocal("ac_zbjlds_rewardDisplay"), width = 530, height = 650}
        td:init(initData)
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-40,G_SH-190),"","ac_szrh_reward.png","ac_szrh_reward.png",jlyl,{anchorCcp=ccp(0.5,0.5),childNum=5})

    local gotoFunc = function()
        if G_checkClickEnable() == false then
            do
                return
            end
        else
            base.setWaitTime = G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)

        if armyUniformTechVoApi:checkOpen(true) then
            local function callFunc()

            end
            armyUniformTechVoApi:showMainDialog(self.layerNum+1, callFunc)
        end 
    end
    G_addBtn(self.bgLayer,self.layerNum,ccp(G_SW-70,G_SH-325),getlocal("achievement_goto"),"newUI_btn4.png","newUI_btn4.png",gotoFunc,{anchorCcp=ccp(0.5,0.5),scale=0.8})

    local getReward = function()
        if base.serverTime < vo.et - 86400 then
            G_showTipsDialog(getlocal("ac_Hfdz_task_tab2_lb7"))
            do return end
        end
        if myRank == 0 then
            G_showTipsDialog(getlocal("backstage30816"))
            do return end
        end
        local cb = function(fn,data)
            local ret, sData = base:checkServerData(data)
            if ret == true and sData.data.szrh then
                acSzrhVoApi:updata(sData.data.szrh)
                if sData.data.szrh.reward then
                    FormatItem2(sData.data.szrh.reward,true,true)
                end
                self.rewardBtn:setEnabled(false)
            end
        end
        socketHelper:szrh_recerank(cb)
    end
    self.rewardBtn = G_addBtn(self.bgLayer,self.layerNum,ccp(520,50),getlocal("newGiftsReward"),"newUI_btn5.png","newUI_btn5.png",getReward,{anchorCcp=ccp(0.5,0.5)})
    if vo.rankGot ~= 0 then
        self.rewardBtn:setEnabled(false)
    end
    if myRank == 0 then
        self.rewardBtn:setEnabled(false)
    end
end

function acSzrhTab2:tvHandler(cell,idx,cellH)
    local data = self.rankData[idx+1]
    G_addScale9Sp(cell,ccp(320,55),"ac_bbw_rank_bkg4.png",CCRect(0,0,0,0),CCSizeMake(630,107),{anchorCcp=ccp(0.5,0.5)})
    if idx < 3 then
        G_addSp(cell,ccp(5,55),"ac_szrh_rank"..(idx+1)..".png",{anchorCcp=ccp(0,0.5),noTouch=true})
    else
        G_addSp(cell,ccp(60,55),"common_rank4Icon.png",{anchorCcp=ccp(0.5,0.5),noTouch=true})
        G_addLb(cell,ccp(60,55),""..(idx+1),20,{anchorCcp=ccp(0.5,0.5)})
    end

    local head = playerVoApi:getPlayerPhotoSpGroup(data[4],{data[5],data[6]},"Icon_BG.png",nil)
    head:setPosition(ccp(140,cellH/2))
    head:setAnchorPoint(ccp(0.5,0.5))
    head:setOpacity(255)
    cell:addChild(head,3)

    G_addLb(cell,ccp(200,55),data[3],G_getLS(20,16),{anchorCcp=ccp(0,0.5)})

    G_addLb(cell,ccp(580,55),data[7],20,{anchorCcp=ccp(0.5,0.5)})
end