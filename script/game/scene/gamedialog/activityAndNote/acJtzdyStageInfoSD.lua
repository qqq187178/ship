
-- 军团总动员 段位展示
acJtzdyStageInfoSD=newSmallDialog:new()

function acJtzdyStageInfoSD:new()
    local nc={}
    setmetatable(nc,self)
    self.__index=self

    return nc
end

function acJtzdyStageInfoSD:dispose()

end

function acJtzdyStageInfoSD:initOtherParams(params)
    
end

function acJtzdyStageInfoSD:initContent()

    local mainBg = G_addScale9Sp(self.contentBg, ccp(self.conW/2,self.conH), "newUI_bkg6.png", CCRect(13,13,2,2), CCSizeMake(self.conW-12,250), {anchorCcp=ccp(0.5,1), childNum=1})
    local stageCfg = acJtzdyVoApi:getCfg("stageList")
    local stageNum = #stageCfg
    local listTv = nil
    local selectStage = acJtzdyVoApi:getStage()
    local stageSpList = {}
    local arrowSp = nil
    local tvHeight = G_getH(mainBg)
    local descLb = G_addWrapLb(self.contentBg, ccp(G_getW(self.contentBg)/2, (G_getPy(mainBg)-G_getH(mainBg))/2), acJtzdyVoApi:getStageDesc(selectStage), G_getLS(20,16), G_getW(self.contentBg)-50, {fColor=G_weakWarningColor,anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})

    local function clickStageHandler(p1,p2,tag)
        if listTv and listTv:getScrollEnable()==true and listTv:getIsScrolled()==false then
            if not G_checkClickEnable() then
                do return end
            else
                base.setWaitTime = G_getCurDeviceMillTime()
            end
            PlayEffect(audioCfg.mouseClick)
            local stage = tag-10
            if selectStage ~= stage then
                selectStage = stage
                if arrowSp and G_isNull(arrowSp) == false then
                    arrowSp:setPositionX(G_getPx(stageSpList[selectStage]))
                end
                if descLb and G_isNull(descLb) == false then
                    descLb:setString(acJtzdyVoApi:getStageDesc(selectStage))
                end
            end
        end
    end

    -- 显示部队列表
    local function showTvCallBack(handler,fn,idx,cel)
        if fn=="numberOfCellsInTableView" then
            return 1
        elseif fn=="tableCellSizeForIndex" then
            return CCSizeMake(200*stageNum,tvHeight)
        elseif fn=="tableCellAtIndex" then
            local cell=CCTableViewCell:new()
            cell:autorelease()

            for k,v in pairs(stageCfg) do
                local sp = G_addSp(cell, ccp(100+200*(k-1),tvHeight-45), "acJtzdy_stage"..v.stage..".png", {tag=10+v.stage, scale=0.8, callFun=clickStageHandler, layerNum=self.layerNum, touchNum=3, anchorCcp=ccp(0.5,1), childNum=3})
                stageSpList[v.stage] = sp

                G_addWrapLb(sp, ccp(G_getW(sp)/2,G_getH(sp)+25), acJtzdyVoApi:getStageStr(v.stage), G_getLS(20,16)/0.8, 180, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})

                if k == selectStage then
                    G_addWrapLb(cell, ccp(G_getPx(sp),G_getPy(sp)-G_getH(sp)+12), getlocal("ac_jtzdy_stageCur"), G_getLS(20,16), 200, {anchorCcp=ccp(0.5, 0.5),lbType="center",lbTypeV="center",childNum=3})
                end
            end
            arrowSp = G_addSp(cell, ccp(G_getPx(stageSpList[selectStage]),8), "acJtzdy_stageArrow.png", {noTouch=true, scale=0.8, anchorCcp=ccp(0.5,0), childNum=3})

            return cell
        elseif fn=="ccTouchBegan" then
            return true
        elseif fn=="ccTouchMoved" then
        elseif fn=="ccTouchEnded"  then
        end
    end

    local hd=LuaEventHandler:createHandler(showTvCallBack)
    listTv=LuaCCTableView:createHorizontalWithEventHandler(hd,CCSizeMake(G_getW(mainBg),tvHeight),nil)
    listTv:setPosition(0,0)
    listTv:setTableViewTouchPriority(-(self.layerNum-1)*20-4)
    listTv:setMaxDisToBottomOrTop(0)
    mainBg:addChild(listTv,1)
end


