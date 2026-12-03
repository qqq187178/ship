acJsctTab2={}

function acJsctTab2:new()
    local nc = {}
    setmetatable(nc, self)
	self.__index=self
    nc.proItem = {}
    nc.stageSpArr = {}
    nc.proItemArr = {}
    self.aniNum = 0  --播放几个阶段的动画
	return nc
end	

function acJsctTab2:init(layerNum, parent)
    self.bgLayer = CCLayer:create()
    self.layerNum = layerNum
    self.parent = parent
    
    self:initView()
    self:initTableView()
    return self.bgLayer
end

function acJsctTab2:initView()
    self.vo= acJsctVoApi:getAcVo()
    self.rl = self.vo.rl
    self.stage = acJsctVoApi:getStage()
    local banner = G_addSp_noPlist(self.bgLayer, "public/acJsct/ac_Jsct_bg.jpg", ccp(G_SW / 2,G_SH - 78), {anchorCcp=ccp(0.5,1)})
    local tfl = G_addSp(self.bgLayer,ccp(490,G_SH - 435),"ac_Jsct_kuang.png",{noTouch = true,anchorCcp = ccp(0.5,0.5)})
    local tips1 = G_addWrapLb(tfl,ccp(G_getW(tfl)/ 2,G_getH(tfl) - 28),getlocal("ac_jsct_tab2_tips1"),G_getLS(16,14),250,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
    local tips2 = G_addWrapLb(tfl,ccp(G_getW(tfl)/ 2,30),getlocal("ac_jsct_tab2_tips2",{self.vo.acCfg.numLimit}),G_getLS(18,16),250,{anchorCcp=ccp(0.5,0.5),lbType = "center"})
    local nowDay=math.floor((self.vo.et - 86400 - base.serverTime)/(60*60*24))
    self.tips3 = G_addWrapLb(self.bgLayer,ccp(G_SW / 2,42),getlocal("ac_jsct_tab2_tips3",{nowDay}),G_getLS(18,16),G_SW,{anchorCcp=ccp(0.5,0.5),lbType = "center",fColor = ccc3(227,139,105)})

    local function getfunc()
        self:getBtnFunc()
    end
    local getBtn,temp,getBtnLb=G_addBtn(self.bgLayer, self.layerNum, ccp(G_SW / 2,92),getlocal("ac_jsct_btn_str1"), "newUI_btn7.png", "newUI_btn7.png", getfunc, {anchorCcp=ccp(0.5,0.5), scale=1})
    self.getBtn = getBtn
    self.getBtnLb = getBtnLb

    self:initProItem()
    
    local MH = 1136
    local posCfg = {
        ccp(356,G_SH - (MH - 774)),
        ccp(221.5,G_SH - (MH - 796)),
        ccp(385,G_SH - (MH - 837.5)),
        ccp(304,G_SH - (MH - 858.5))
    }

    for i = 1, 4 do
        local imgStr = "ac_Jsct_pro" .. (i + 1) .. ".png"
        local sp = G_addSp(self.bgLayer,posCfg[i],imgStr,{noTouch = true,anchorCcp = ccp(0.5,0.5)})
        self.stageSpArr[i] = sp
        sp:setVisible(i <= self.stage)
    end
end

function acJsctTab2:updateUI()
    for key, value in pairs(self.proItem) do
        value.proNum:setString(acJsctVoApi:getJsctProNum(key))
    end
    local isLj = acJsctVoApi:acIsStop()
    if isLj then
        self.tips3:setVisible(false)
        self.getBtnLb:setString(getlocal("ac_jsct_btn_str2"))
    else
        self.getBtnLb:setString(getlocal("ac_jsct_btn_str1"))
    end
    if self.vo.rr == 1 then
        self.getBtn:setEnabled(false)
        self.tips3:setVisible(false)
        self.getBtnLb:setString(getlocal("activity_hadReward"))
    end
end

function acJsctTab2:getBtnFunc()
    if self.vo.rr == 0 then
        local isLj = acJsctVoApi:acIsStop()
        if isLj then                                      --领奖
            local maxNum = acJsctVoApi:getCurMaxProNum()  
            if maxNum < self.vo.acCfg.numLimit then
                G_showTipsDialog(getlocal("ac_jsct_tab2_tips2",{self.vo.acCfg.numLimit}))
                return 
            end
            if  self.vo.cr[2] == 0 or self.vo.cr[3] == 0 then
                G_showTipsDialog(getlocal("ac_jsct_tab2_tips5"))
                return 
            end
           
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jsct then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acJsctVoApi:updateData(sData.data.jsct)
                        FormatItem2(sData.data.jsct.reward, true, true)
                        self.tv:reloadData()
                        self:updateUI()
                        local ani = G_addOneEff(self.bgLayer, ccp(310,(1136 - 330)), 11, "ac_jsct_eff_d_", {isOne = true,delay = 0.1, childNum=10, startIdx = 0,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
                    end
                end
            end
            socketHelper:jsct_reward(callback)
        else              
            -- local isok = acJsctVoApi:costIsOk()  --兑换
            -- if not isok then
            --     G_showTipsDialog(getlocal("ac_jsct_tab2_tips4"))
            --     return 
            -- end
            local function callback(fn,data)
                local ret,sData=base:checkServerData(data)
                if ret==true and sData.data.jsct then
                    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"})== true then
                        acJsctVoApi:updateData(sData.data.jsct)
                        self.tv:reloadData()
                        self:updateUI()
                        self:showEffect()
                        self.parent:refreshRedPoint()
                    end
                end
            end
            socketHelper:jsct_exchange(callback)
        end
    end
end

function acJsctTab2:tick()
    local isLj = acJsctVoApi:acIsStop()
    if self.vo.rr == 0 then
        if isLj then
            self.getBtnLb:setString(getlocal("ac_jsct_btn_str2"))
        else
            self.getBtnLb:setString(getlocal("ac_jsct_btn_str1"))
        end
    else
        if isLj then
            self.tips3:setVisible(false)
        end
    end
    local nowDay=math.floor((self.vo.et - 86400 - base.serverTime))
    if nowDay < 86400 and nowDay > 0 then
        if self.tips3 and tolua.cast(self.tips3, "CCLabelTTF") then
            local timeTickStr = GetTimeStrForFleetSlot(nowDay)
            self.tips3:setString(getlocal("ac_jsct_time_str",{timeTickStr}))
        end
    else
        if isLj then
            self.tips3:setVisible(false)
        end
    end
end

function acJsctTab2:initProItem()
    local MH = 1136
    local proCfg = {
        {npos = ccp(72,G_SH-(MH - 830.87)),ipos = ccp(54,57),tpos = ccp(55.5,91.5),tpos1 = ccp(56.5,23.5)},
        {npos = ccp(446.7,G_SH-(MH - 803.87)),ipos = ccp(54,57),tpos = ccp(55.5,91.5),tpos1 = ccp(56.5,23.5)},
        {npos = ccp(75.2,G_SH-(MH - 677.52)),ipos = ccp(54,57),tpos = ccp(55.5,91.5),tpos1 = ccp(56.5,23.5)},
    }
    local rdList = FormatItem(self.vo.acCfg.activeProp)
    local iWidth = 110
    for i = 1,#proCfg do
        local cfg= proCfg[i]
        local rd = rdList[i]
        local rnode = G_addNode(self.bgLayer,cfg.npos,{size = CCSizeMake(iWidth,iWidth),anchorCcp = ccp(0,0)})
        local rfloor = G_addSp(rnode,ccp(55,55),"ac_Jsct_qp.png",{noTouch = true,anchorCcp = ccp(0.5,0.5)})
        local item = G_addItem(rnode,self.layerNum+1,cfg.ipos,100,rd,{isNoBg = true,anchorCcp = ccp(0.5,0.5),tag = i})
        local proName = G_addWrapLb(rnode,cfg.tpos1,rd.name,G_getLS(18,16),iWidth,{anchorCcp=ccp(0.5,0.5),lbType = "center",fColor = ccc3(0,0,0)})
        local proNum = G_addWrapLb(rnode,cfg.tpos,"",G_getLS(18,16),iWidth,{anchorCcp=ccp(0.5,0.5),lbType = "center",fColor = ccc3(0,0,0)})
        self.proItem[i] = {proNum = proNum,item = item,rnode = rnode}
    end
end

function acJsctTab2:initTableView()
    self.taskLayer=CCLayer:create()
    self.taskLayer:setContentSize(CCSizeMake(G_SW,G_SH))
    self.taskLayer:setPosition(0,0)
    self.bgLayer:addChild(self.taskLayer)

    self.taskData = self.vo.acCfg.rewardList

    local function callBack(...)
        return self:eventHandler(...)
    end
    local hd= LuaEventHandler:createHandler(callBack)
    self.tv=LuaCCTableView:createWithEventHandler(hd,CCSizeMake(G_SW,370),nil)
    self.bgLayer:setTouchPriority(-(self.layerNum-1)*20-1)
    -- self.tv:setTableViewTouchPriority(-(self.layerNum-1)*20-2)
    self.tv:setPosition(ccp(0,G_SH - 855))
    self.taskLayer:addChild(self.tv)
end


function acJsctTab2:eventHandler(handler,fn,idx,cel)
    local width = G_SW
    local height = 125
    local size = CCSizeMake(width,height)
    if fn=="numberOfCellsInTableView" then
        if(next(self.taskData)==nil)then
            return 0
        end
        return #self.taskData
    elseif fn=="tableCellSizeForIndex" then
        local tmpSize=size
        return  tmpSize
    elseif fn=="tableCellAtIndex" then
        local cell=CCTableViewCell:new()
        cell:autorelease()
        local function cellClick()
            -- body
        end
        local cellNode
        local cellIndex = idx + 1
        local cellData = self.taskData[idx + 1]
        if cellData then
            local backSprie =LuaCCScale9Sprite:createWithSpriteFrameName("newUI_bkg6.png",CCRect(14, 14, 1, 1),cellClick)
            backSprie:setContentSize(CCSizeMake(620, height - 5))
            backSprie:setAnchorPoint(ccp(0,0))
            backSprie:setTag(1000+idx)
            backSprie:setPositionX(12)
            -- backSprie:setTouchPriority(-(self.layerNum-1)*20-2)
            cell:addChild(backSprie)
            local rd1 = FormatItem(cellData.cost)[1]
            local item1,scale1= G_addItem(backSprie,self.layerNum+1,ccp(60,60),100,rd1,{isShowNum = false,isHideInfoPanelNum = true,anchorCcp = ccp(0.5,0.5),tag = cellIndex})
            self.proItemArr[cellIndex] = item1
            local ns = G_addSp(backSprie,ccp(506,60), "ac_Jsct_ns.png", {noTouch = true,anchorCcp = ccp(0.5,0.5)})

            local rd2,item2
            if cellData.r then
                rd2 = FormatItem(cellData.r)[1]
                item2 = G_addItem(backSprie,self.layerNum+1,ccp(506,60),100,rd2,{isShowNum = true,anchorCcp = ccp(0.5,0.5),tag = cellIndex})  
            else
                local rk = self.vo.cr[cellIndex]
                if rk ~= 0 then
                    ns:setVisible(false)
                    rd2 = acJsctVoApi:getChooseReward(cellIndex,rk)
                    item2 = G_addItem(backSprie,self.layerNum+1,ccp(506,60),100,rd2,{isShowNum = true,anchorCcp = ccp(0.5,0.5),tag = cellIndex})  
                else
                    ns:setVisible(true)
                    local red = G_createTipSp(ns,ccp(100,100),1,true)
                    red:setAnchorPoint(ccp(1,1))
                end
            end

            local function goBtnCallback1(idx,y)
                self:goBtnBack(idx)
            end
            local goBtn,btnLable=GetButtonItem("ac_Jsct_change.png","ac_Jsct_change.png","ac_Jsct_change.png",goBtnCallback1,idx + 1,"",22,7)
            goBtn:setAnchorPoint(ccp(0.5,0.5))
            goBtn:setSelectedImage(nil)
            local bigRewardMenu=CCMenu:createWithItem(goBtn)
            bigRewardMenu:setTouchPriority(-(self.layerNum-1)*20-4)
            bigRewardMenu:setPosition(ccp(590.5,57))
            backSprie:addChild(bigRewardMenu)
            bigRewardMenu:setVisible(cellIndex > 1)
          
            local text_floor =G_addSp(backSprie, ccp(352,56.1), "ac_Jsct_jt.png", {anchorCcp=ccp(0.5,0.5)})

            local text_floor =G_addSp(backSprie, ccp(178,32.5), "ac_Jsct_nf.png", {anchorCcp=ccp(0.5,0.5)})

            local proName = G_addWrapLb(backSprie,ccp(129,96),rd1.name,G_getLS(22,18),400,{anchorCcp=ccp(0,0.5),lbType = "left",fColor = ccc3(101,227,254)})
            
            local tips = G_addWrapLb(backSprie,ccp(129,61),getlocal("ac_jsct_item_tips1"),G_getLS(18,16),400,{anchorCcp=ccp(0,0.5),lbType = "left"})

            local proNum = G_addWrapLb(backSprie,ccp(174,33),"",G_getLS(18,16),400,{anchorCcp=ccp(0.5,0.5),lbType = "center"})

            local lb_exchange = G_addWrapLb(backSprie,ccp(343,79.4),getlocal("ac_jsct_item_exchange",{rd1.num,1}),G_getLS(18,16),400,{anchorCcp=ccp(0.5,0.5),lbType = "center"})

            cellNode = {goBtn = goBtn,lb_exchange = lb_exchange,proNum = proNum}
        end
        self:updateCell(cellNode,idx + 1)
        return cell
    elseif fn=="ccTouchBegan" then
        return true
    elseif fn=="ccTouchMoved" then

    elseif fn=="ccTouchEnded"  then
       
    end
end

function acJsctTab2:updateCell(cell,idx)
    -- cell.lb_exchange:setString(getlocal("ac_jsct_item_exchange",{3,1}))
    cell.proNum:setString(self.vo.rl[idx])
    cell.goBtn:setVisible(idx > 1)
    local isLj = acJsctVoApi:acIsStop()
    if isLj then
        if self.vo.cr[idx] == 0 then
            cell.goBtn:setVisible(true)
        else
            cell.goBtn:setVisible(false)
        end
    end
end 

function acJsctTab2:goBtnBack(idx)
    require "luascript/script/game/scene/gamedialog/activityAndNote/acJsctChooseRewardSD"
    local td = acJsctChooseRewardSD:new()
    local initData = {
        layerNum = self.layerNum + 10,
        titleStr = getlocal("ac_concharge_lab2"),
        noTouch = true,
        dataTb = {
            idx = idx,
            okCallBack = function()
                self:updateUI()
                self.tv:reloadData()
                self.parent:refreshRedPoint()
            end
        },
    }
    td:init(initData)
end

function acJsctTab2:showEffect()
    local curStage = acJsctVoApi:getStage()
    if self.stage == 0 then
        self.stage = 1
    end
    if curStage > self.stage then
        self.aniNum = self.stage
        self:showAni(self.aniNum)
    else
        for key, value in pairs(self.proItemArr) do
            if self.vo.rl[key] > self.rl[key] then
                G_addOneEff(value, getCenterPoint(value), 9, "ac_jszlg_numUnlock_",{rotation = 180,startIdx=0,delay=0.1,isOne=true,childNum=5,isblend=false, scale=1.2})
            end
        end
        self.rl = self.vo.rl
    end
end

function acJsctTab2:showAni()
    local curStage = acJsctVoApi:getStage()
    if self.aniNum > curStage then
        self.stage = curStage
        return 
    end
    local MH = 1136
    local posArr = {
        ccp(273,(MH - 327)),
        ccp(213,(MH - 267)),
        ccp(380,(MH - 247)),
        ccp(293,(MH - 242)),
    }
    local function callBack()
        --动画结束
        self.aniNum = self.aniNum + 1
        if self.aniNum > 4 then
            --播放最终动画
            -- self:delayBack(function ()
            --     local ani = G_addOneEff(self.bgLayer, ccp(310,(MH - 330)), 11, "ac_jsct_eff_d_", {isOne = true,delay = 0.1, childNum=10, startIdx = 0,scale=2,blendInfo={GL_SRC_ALPHA,GL_ONE}})
            -- end,0.3)
            return 
        else 
            self:showAni()
        end
    end
    local ani = G_addOneEff(self.bgLayer, posArr[self.aniNum], 11, "ac_jsct_eff_s_", {callBack = callBack,isOne = true,delay = 0.1, childNum=10, startIdx = 0,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    if self.aniNum == 1 then
        local ani = G_addOneEff(self.bgLayer, ccp(433,MH - 290), 11, "ac_jsct_eff_s_", {isOne = true,delay = 0.1, childNum=10, startIdx = 0,scale=1,blendInfo={GL_SRC_ALPHA,GL_ONE}})
    end

    local m = 1 / 30
    local sp = self.stageSpArr[self.aniNum]
    if sp then
        sp:setOpacity(0)
        sp:setVisible(true)
        local fade = CCFadeTo:create(m * 30,255)
	    local arr = CCArray:create()
        local call = CCCallFunc:create(function()
            sp:setOpacity(255)
        end)
	    arr:addObject(fade)
        arr:addObject(call)
        sp:runAction(CCSequence:create(arr))
    end
end

function acJsctTab2:delayBack(callBack,time)
    local time = time or 0.5
    local delay=CCDelayTime:create(time)
    local callFunc1=CCCallFuncN:create(callBack)
    local acArr1=CCArray:create()
    acArr1:addObject(delay)
    acArr1:addObject(callFunc1)
    local seq1=CCSequence:create(acArr1)
    self.bgLayer:runAction(seq1)
end

function acJsctTab2:dispose()
   self.stageSpArr = {}
   self.proItemArr = {}
    G_rj("public/acJsct/ac_Jsct_bg.jpg")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
