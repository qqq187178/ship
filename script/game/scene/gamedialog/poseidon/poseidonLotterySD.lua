poseidonLotterySD=newSmallDialog:new()

function poseidonLotterySD:new()
    local nc={}
    setmetatable(nc, self)
    nc.dialogWidth = G_SW
    nc.dialogHeight = G_SH
    self.__index=self
    self.curIndex = 1
    self.bkg = "BlackBg.png"
    self.bkgRect = CCRect(2,2,2,2)
    self.upBtnArr= {}
    G_ap("public/armyUniform/armyUniformImage3")
    return nc
end 

function poseidonLotterySD:initContent()
    self.bgLayer:setOpacity(0)
    self.closeBtnItem:setVisible(false)
    self.bgLayer:setTouchPriority(- (self.layerNum - 1) * 20 - 1)
    poseidonVoApi:resetLotteryNum()
    self:initTableView()
end

function poseidonLotterySD:initTableView()
    local midBg = G_addSp_noPlist(self.bgLayer, "public/poseidon/pd_lottery_bg.png", ccp(G_SW/ 2,G_SH / 2), {anchorCcp=ccp(0.5,0.5)})
    local mw,mh = G_getW(midBg),G_getH(midBg)
    self.midBg = midBg

    local x ,y = 492 / 2 + 73,233 + 8
    AddProgramTimer(midBg,ccp(x,y),11,22,"","pdn_equip_proBg.png","pdn_equip_pro.png",33,1)
    local progress = tolua.cast(midBg:getChildByTag(11),"CCProgressTimer")
    -- progress:setPercentage(0)
    local lb_pro = G_addLb(midBg, ccp(x,y),"100/200", 20, {childNum = 3,anchorCcp=ccp(0.5,0.5), tag=666})

    self.tipsLb = G_addWrapLb(midBg, ccp(G_SW / 2,300),"", 18,G_SW, {fColor = ccc3(249,169,98),anchorCcp=ccp(0.5,0.5), lbType="center"})


    local closeFunc = function()
        self:close()
    end
  
    local close = G_addSp(self.midBg,ccp(G_SW - 48,mh - 6),"newUI_deldel2.png",{callFun = closeFunc,layerNum = self.layerNum ,anchorCcp=ccp(1,0)})

    local boxTouch = function()
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        local rnum = poseidonVoApi:getCanRewardNum()
        if rnum <= 0 then
            -- G_showTipsDialog(getlocal("schedule_not_finish"))
            return 
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                poseidonVoApi:initData(sData.data)
                if sData.data.reward then
                    FormatItem2(sData.data.reward, true, true)
                end
                self:updateUI()
            end
        end 
        socketHelper:poseidon_reward(rnum,realSwitchSubTab)
    end
    local boxSp = G_addSp(midBg,ccp(G_SW - 42,y),"pdn_lottery_box2_1.png",{childNum = 3,layerNum=self.layerNum, touchNum=2, callFun=boxTouch,anchorCcp=ccp(1,0.5),})

    self.boxSp = boxSp
    self.pro_lb = lb_pro
    self.progress = progress

    self:initLotterBtn()
    self:updateUI()
end

function poseidonLotterySD:initLotterBtn()
    if self.upBtnNode and G_isNull(self.upBtnNode) == false then
        self.upBtnNode:removeAllChildrenWithCleanup(true)
        self.upBtnNode = nil
    end
    self.upBtnNode = G_addNode(self.midBg,ccp(0,0),{size = CCSizeMake(640,720), anchorCcp = ccp(0,0)})

    self.upBtnArr = {}
    
    local drawFunc = function(tag)
        if G_checkClickEnable()==false then
            do
                return
            end
        else
            base.setWaitTime=G_getCurDeviceMillTime()
        end
        PlayEffect(audioCfg.mouseClick)
        local lnum = poseidonVoApi:getLotteryNum()
        if lnum <= 0 then
            G_showTipsDialog(getlocal("poseidon_lotter_tips2"))
            return 
        end
        local dnum = tag == 1 and 1 or 10
        local use = true
        if self.upBtnArr[tag] and self.upBtnArr[tag].rType == "u" then
            use = false
        end
        local function realSwitchSubTab(fn,data)
            local ret,sData=base:checkServerData(data)
            if ret==true and sData.data then
                poseidonVoApi:initData(sData.data,true)
                if self.upBtnArr[tag] and self.upBtnArr[tag].rKey then
                    local key = self.upBtnArr[tag].rKey
                    local num = self.upBtnArr[tag].rNum
                    bagVoApi:useItemNumId(tonumber(RemoveFirstChar(key)),num)
                    if key and num then
                        playerVoApi:useResNum(key, num)
                    end
                end
                if sData.data.reward then
                    local rTb = {}
                    for k, v in pairs(sData.data.reward) do
                        local rData = FormatItem(v)[1]
                        table.insert(rTb, rData)
                        G_addPlayerAward(rData.type,rData.key,rData.id,rData.num)
                    end
                    G_lotteryDisplayRewardAction(self.bgLayer,self.layerNum+1,rTb, { confirmPic="newUI_btn4.png", endCallBack=nil})
                end
                self:initLotterBtn()
                self:updateUI()
            end
        end 
        socketHelper:poseidon_lottery(dnum,use,realSwitchSubTab)
    end
    local costList = poseidonVoApi:getLotteryCostItem()
    local len = 2
    for i = 1, len do
        local isOne = i == 1
        local x = isOne and G_SW / 2 - 36 - 78 or G_SW / 2 + 36 + 78
        local bstr = isOne and "newUI_btn5.png" or "newUI_btn4.png"
        local oy = 54
        local bst = getlocal("ac_hljf_btn",{isOne and 1 or 10})
        local oneBtn,btnMenu = G_addBtn(self.upBtnNode, self.layerNum, ccp(x,oy),bst, bstr, bstr, drawFunc, { tag = i,anchorCcp=ccp(0.5,0)})
        local se_node_gem = G_addNode(oneBtn, ccp(0, G_getH(oneBtn) + 18), {
            anchorCcp = ccp(0.5, 0.5),
        })
        local mW = 0
        local able = true
        local v = costList[i]
        local lnum = poseidonVoApi:getLotteryNum()
        -- for k, v in pairs(costList) do
            local sp_sel = G_addSp(se_node_gem, ccp(mW, 0), v.pic, {
                layerNum = self.layerNum,
                anchorCcp = ccp(0, 0.5),
                scale = 0.5,
            })
            local cnum =v.num
            local pnum = playerVoApi:getResByrkey(v.key)
            if v.type == "p" then
                pnum = bagVoApi:getItemNumId(tonumber(RemoveFirstChar(v.key)))
            end
            local lb_gem = G_addLb(se_node_gem, ccp(G_getPx(sp_sel) + G_getW(sp_sel, true), 0), FormatNumber(cnum) .. "/" .. FormatNumber(pnum) , G_getLS(20, 20), {
                fColor = ccc3(168, 168, 168),
                anchorCcp = ccp(0, 0.5)
            })
            local ox = i == 1 and 10 or 0
            mW = mW + G_getW(sp_sel, true) + G_getW(lb_gem) + ox
            if pnum < v.num then
                able = false
                lb_gem:setColor(G_ColorRed)
            end

            if lnum <= 0 then
                able = false
            end

            if i == 2 then      --剩余次数不足10次 不可10连抽
                local cnum = poseidonVoApi:getLotteryNum()
                if cnum < 10 then
                    able = false
                end
            end

            se_node_gem:setContentSize(CCSizeMake(mW, 1))
            local sw = G_getW(oneBtn) * 0.5
            se_node_gem:setPositionX(G_getW(oneBtn) * 0.5)
            se_node_gem:setAnchorPoint(ccp(0.5, 0.5))
            oneBtn:setEnabled(able)
            self.upBtnArr[i] = {rType = v.type,rKey = v.key,rNum = cnum,btnMenu = btnMenu,upBtn = oneBtn,se_node_gem= se_node_gem,lb = lb_gem}
        -- end
        -- G_addLayerColor(se_node_gem,ccp(0,0),{size = se_node_gem:getContentSize(),color = ccc3(255,0,0)})
    end
end

function poseidonLotterySD:updateUI()
    if G_checkCanRrefreshAfterRequest(self,{layerType="CCLayer"}) == false then
        return
    end
    self.tipsLb:setString(getlocal("poseidon_lotter_tips",{poseidonVoApi:getLotteryNum()}))

    local cur,max = poseidonVoApi:getDrawProRewardNum()
    local pro = cur / max * 100
    pro = pro > 100 and 100 or pro
    self.progress:setPercentage(pro)

    self.pro_lb:setString(cur .."/" .. max)

    local rnum = poseidonVoApi:getCanRewardNum()
    if rnum > 0 then
        G_addRedPointSp(self.boxSp,ccp(70,60))
        G_changeSprite(self.boxSp,"pdn_lottery_box2_2.png")
    else
        G_removeRedPointSp(self.boxSp)
        G_changeSprite(self.boxSp,"pdn_lottery_box2_1.png")
    end
end


function poseidonLotterySD:dispose()
    G_rj("public/poseidon/pd_lottery_bg.png")
    G_rp("public/armyUniform/armyUniformImage3")
    if self.bgLayer then
        self.bgLayer:removeFromParentAndCleanup(true)
        self.bgLayer=nil
    end
end
