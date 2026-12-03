acZlcbPhbDialog = smallDialog:new()

function acZlcbPhbDialog:new()
	local nc={}
	setmetatable(nc,self)
	self.__index=self
	return nc
end

function acZlcbPhbDialog:init(layerNum, dialogSize, acDialog)
    base:addNeedRefresh(self)
    self.layerNum = layerNum
    self.acDialog = acDialog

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

	local vo=acZlcbVoApi:getAcVo()
	local acCfg = acZlcbVoApi:getCfg()
	-- self.reward = FormatItem(acCfg.rewardList[key], true, true) -- 奖励配置
	self.cellHight = 140
	self.itemWidth = 130


    local titleLb = GetTTFLabelWrap(getlocal("ac_zlcb_phb"),22,CCSizeMake(self.bgSize.width-20,0),kCCTextAlignmentCenter,kCCVerticalTextAlignmentCenter)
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

    self.day,self.curHour, self.curMin, self.curSec = acZlcbVoApi:getCountdown()
    -- self.djs = GetTTFLabel(getlocal("ac_zlcb_phbDjs",{self.curHour,self.curMin,self.curSec}),20)
    if self.curHour < 10 then
        self.curHour = "0"..self.curHour
    end
    if self.curMin < 10 then
        self.curMin = "0"..self.curMin
    end
    if self.curSec < 10 then
        self.curSec = "0"..self.curSec
    end
    local timeStr = getlocal("ac_zlcb_djs",{self.day,self.curHour,self.curMin,self.curSec})
    if vo.et < base.serverTime then
        timeStr = getlocal("ac_zlcb_djs1",{self.day,self.curHour,self.curMin,self.curSec})
    end
    self.djs = G_addLb(dialogBg,ccp(self.bgSize.width*0.5,self.bgSize.height-60),timeStr,20,{anchorCcp=ccp(0.5,1)})

    self.tvW = self.bgSize.width
    self.tvH = 110
    self.rankList = {}

    local rankCb= function(fn,data)
        local ret, sData = base:checkServerData(data)
        if ret == true and sData.data.ranklist then
            local voRankList = sData.data.ranklist
            for i=1,50,1 do
                local pName = "名字一共七个字"
                local juntuan = "军团名字"
                local tx = "acZlcb_mrtx.png"
                local gj = "acZlcb_mrgj.png"
                local score = 10000-i
                local kuang = "acZlcb_mrgj.png"
                if vo ~= nil and voRankList ~= nil and voRankList[i] ~= nil then
                    pName = voRankList[i].name
                    juntuan = voRankList[i].alliance_name
                    if juntuan == "" then
                        juntuan = getlocal("ac_zlcb_wjt")
                    end
                    tx = voRankList[i].pic
                    gj = voRankList[i].picAdd
                    kuang = voRankList[i].picBox
                    score = voRankList[i].point
                end
                self.rankList[i] = {pName=pName,juntuan=juntuan,tx=tx,gj=gj,score=score,kuang=kuang}
            end
            local function callFun(cell,idx,cellH)
                self:tvHandler(cell,idx,cellH)
            end
            local function callFun2(isMoved)
                self.isMoved = isMoved
            end
            self.tv = G_addTv(dialogBg,ccp(0,220),self.layerNum,CCSizeMake(self.bgSize.width,540),callFun,callFun2,self.tvH,#voRankList)
            if #voRankList ==0 then
                self.noDataLb = G_addLb(self.bgLayer, ccp(self.bgSize.width/2, self.bgSize.height/2+30), getlocal("serverWarLocal_noData"), G_getLS(20, 18), {anchorCcp=ccp(0.5, 0.5)})
            end
        
            local bgStr = "ac_zlcb_phjl.png"
            local bg = G_addScale9Sp(self.bgLayer,ccp(5,100),bgStr,CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-10,self.tvH-10),{anchorCcp=ccp(0,0),childNum=0})
        
            local myRank = vo.myRank

            if myRank == 1 then
                G_addSp(self.bgLayer,ccp(5,100),"acZlcb_rankList_1st.png",{anchorCcp=ccp(0,0),childNum=0})
            elseif myRank == 2 then
                G_addSp(self.bgLayer,ccp(5,100),"acZlcb_rankList_2nd.png",{anchorCcp=ccp(0,0),childNum=0})
            elseif myRank == 3 then
                G_addSp(self.bgLayer,ccp(5,100),"acZlcb_rankList_3rd.png",{anchorCcp=ccp(0,0),childNum=0})
            elseif myRank>0 and myRank <= 100 then
                G_addLb(bg,ccp(45,self.tvH/2),""..(myRank),20,{anchorCcp=ccp(0,0.5)})
            else
                G_addWrapLb(bg,ccp(20,self.tvH/2),getlocal("ac_zlcb_wsb"),G_getLS(20,16),100,{anchorCcp=ccp(0,0.5)})
            end
        
            
            -- local txSp = G_addSp(cell,ccp(120,cellH/2),"acZlcb_mrtx.png",{anchorCcp=ccp(0.5,0.5)})
            -- local gjSp = G_addSp(cell,ccp(120,cellH/2),"acZlcb_mrgj.png",{anchorCcp=ccp(0.5,0.5)})
            -- local txSp = G_addScale9Sp(bg,ccp(140,self.tvH/2),"acZlcb_mrtx.png",CCRect(0,0,0,0),CCSizeMake(80,80),{anchorCcp=ccp(0.5,0.5)})
            -- local gjSp = G_addScale9Sp(bg,ccp(140,self.tvH/2),"acZlcb_mrgj.png",CCRect(0,0,0,0),CCSizeMake(80,80),{anchorCcp=ccp(0.5,0.5)})
        
            local myName = playerVoApi:getPlayerName()
            local jtName = getlocal("ac_zlcb_wjt")
            if allianceVoApi:getSelfAlliance() ~= nil then
                jtName = allianceVoApi:getSelfAlliance().name    
            end
            local myScore = 0
            if vo~=nil and vo.myScore ~= nil then
                myScore = vo.myScore
            end
        
            local myTx = playerVoApi:getPic()
            local myBox
            local myAdd
            local photoBoxTb = playerVoApi:getPicOther()
            if photoBoxTb then 
                myBox = photoBoxTb[1]
                myAdd = photoBoxTb[2]
            end

            local nilFunc = function()
                
            end
            local photoSp = playerVoApi:getPlayerPhotoSpGroup(myTx,{myBox,myAdd},"Icon_BG.png",nilFunc)
            photoSp:setAnchorPoint(ccp(0.5,0.5))
            photoSp:setPosition(140,self.tvH/2+100)
            self.bgLayer:addChild(photoSp)
            local nameLb = G_addLb(bg,ccp(195,self.tvH-40),myName,18,{anchorCcp=ccp(0,0.5)})
            local jtLb = G_addLb(bg,ccp(195,40),jtName,18,{anchorCcp=ccp(0,0.5)})
            local scoreLb = G_addLb(bg,ccp(self.bgSize.width-105,self.tvH/2),myScore,18,{anchorCcp=ccp(0,0.5)})
        
            local phjlFun = function()
                require "luascript/script/game/scene/gamedialog/activityAndNote/acZlcbPhjlDialog"
                local openDialog=acZlcbPhjlDialog:new()
                local sd = openDialog:init(self.layerNum+1, CCSizeMake(540, 720))
                sceneGame:addChild(sd,self.layerNum+1)     
            end
            local phjlPic = "ac_zlcb_btn_phjl.png"
            local phbBtn = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width-60,50), "", phjlPic, phjlPic, phjlFun, {anchorCcp=ccp(0.5,0.5),enabled=true})
            G_addWrapLb(self.bgLayer,ccp(10,50),getlocal("ac_zlcb_sbtj"),G_getLS(20,16),100,{anchorCcp=ccp(0,0.5)})
            local phItem = G_addSp(self.bgLayer,ccp(120,50),"propIcon_p6617.png",{anchorCcp=ccp(0.5,0.5)})
            phItem:setScale(0.5)
            G_addLb(self.bgLayer,ccp(150,50),""..acCfg.rankLimit,20,{anchorCcp=ccp(0,0.5)})
        
            local ljStr = getlocal("ac_zlcb_lq")
            local ljPic = "newUI_btn3.png"
            local lqCallFun = function()
                print("==================领取排行奖励")
                local rewardCb = function(fn,data)
                    local ret, sData = base:checkServerData(data)
                    if ret == true and sData.data.zlcb then
                        acZlcbVoApi:updateData(sData.data.zlcb)
                        self.btnStr:setString(getlocal("ac_zlcb_ylq"))
                        self.ljBtn:setEnabled(false)
                        self.acDialog:updateUI()
                        G_dadian2("ac_zlcb_phbjl",1)
                    end
                    if ret == true and sData.data.rewards then
                        FormatItem2(sData.data.rewards,true,true)
                    end
                end
                socketHelper:zlcb_getRankReward(rewardCb)
            end
        
            local LqEnabled = acZlcbVoApi:canReward()==true
            self.ljBtn,self.btnMenum,self.btnStr = G_addBtn(self.bgLayer, self.layerNum, ccp(self.bgSize.width/2,50), ljStr, ljPic, ljPic, lqCallFun, {anchorCcp=ccp(0.5,0.5),enabled=LqEnabled})
        
            if vo ~= nil and vo.gotReward == true then
                ljStr = getlocal("ac_zlcb_ylq")
                self.btnStr:setString(ljStr)
                self.ljBtn:setEnabled(false)
            end
        end
    end
    socketHelper:zlcb_getRankList(rankCb)
    
    return self.dialogLayer
end

function acZlcbPhbDialog:tvHandler(cell,idx,cellH)
    local bgStr = "acZlcb_rankList_other.png"
    -- local bg = G_addSp(cell,ccp(0,0),bgStr,{anchorCcp=ccp(0,0)})
    local bg = G_addScale9Sp(cell,ccp(5,0),bgStr,CCRect(0,0,0,0),CCSizeMake(self.bgSize.width-10,cellH-10),{anchorCcp=ccp(0,0),childNum=0})

    if idx==0 then
        G_addSp(cell,ccp(5,0),"acZlcb_rankList_1st.png",{anchorCcp=ccp(0,0),childNum=0})
    elseif idx==1 then
        G_addSp(cell,ccp(5,0),"acZlcb_rankList_2nd.png",{anchorCcp=ccp(0,0),childNum=0})
    elseif idx==2 then
        G_addSp(cell,ccp(5,0),"acZlcb_rankList_3rd.png",{anchorCcp=ccp(0,0),childNum=0})
    end

    if idx>=3 then
        G_addLb(cell,ccp(50,cellH/2),""..(idx+1),20,{anchorCcp=ccp(0,0.5)})
    end
    if self.rankList[idx+1].tx ~= nil and self.rankList[idx+1].gj ~= nil then
        local head = playerVoApi:getPlayerPhotoSpGroup(self.rankList[idx+1].tx,{self.rankList[idx+1].kuang,self.rankList[idx+1].gj},"Icon_BG.png",nil)
        head:setPosition(ccp(140,cellH/2))
        head:setAnchorPoint(ccp(0.5,0.5))
        head:setOpacity(255)
        cell:addChild(head)
    end

    local nameLb = G_addLb(cell,ccp(200,cellH-40),self.rankList[idx+1].pName,18,{anchorCcp=ccp(0,0.5)})
    local jtLb = G_addLb(cell,ccp(200,40),self.rankList[idx+1].juntuan,18,{anchorCcp=ccp(0,0.5)})
    local scoreLb = G_addLb(cell,ccp(self.bgSize.width-100,cellH/2),self.rankList[idx+1].score,18,{anchorCcp=ccp(0,0.5)})
    local phItem = G_addSp(cell,ccp(self.bgSize.width-150,cellH/2),"propIcon_p6617.png",{anchorCcp=ccp(0.5,0.5)})
    phItem:setScale(0.5)
end

function acZlcbPhbDialog:tick()
    local vo = acZlcbVoApi:getAcVo()
    self.day,self.curHour, self.curMin, self.curSec = acZlcbVoApi:getCountdown()
    if self.curHour < 10 then
        self.curHour = "0"..self.curHour
    end
    if self.curMin < 10 then
        self.curMin = "0"..self.curMin
    end
    if self.curSec < 10 then
        self.curSec = "0"..self.curSec
    end
    local timeStr = getlocal("ac_zlcb_djs",{self.day,self.curHour,self.curMin,self.curSec})
    if vo.et < base.serverTime then
        timeStr = getlocal("ac_zlcb_djs1",{self.day,self.curHour,self.curMin,self.curSec})
    end
    if self.djs ~= nil then
        local lb = tolua.cast(self.djs,"CCLabelTTF")
        if lb then
            lb:setString(timeStr)  
        end
    end
end

function acZlcbPhbDialog:dispose()
    base:removeFromNeedRefresh(self)
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end